;
; ------------------------------------------------------------
;
;   network.pbi
;   This file handles all networking procedures. This is only supported in the Extended version
;   TODO: Work in progress! Networking doesnt really work yet
;
; ------------------------------------------------------------
;

#DEFAULT_PORT_NUMBER = 51231           ;The default port number for Lost Labyrinth

;Networking procedures
Declare JoinLostLabyrinthServer( Hostname$, Port.l )
Declare CreateLostLabyrinthServer(Port.l, NetworkMode.b)

; -------------------------------------------------
; Network player
Structure LabyNetworkPlayer
  ID.w                  ;Unique identifier for this player
  Name.s                ;Nickname
  Ping.l                ;How much ping the player has
  PlayerStatus.b        ;#NETSTATUS of the player
  Icon.b                ;Which character icon it uses
  Skills.w              ;Which skills it has selected
EndStructure


Structure LabyClient
  ConnectionID.i        ;Our connection socket with this client
  ID.w                  ;Unique identifier for this player
  LastContact.l         ;Time since last response
  PingSent.b            ;Are we waiting a ping packet?
  PlayerStatus.b        ;#NETSTATUS of the player
EndStructure


; -------------------------------------------------------------------------------
;Colors
Global Dim PlayerColor.l(4)
PlayerColor(0) = RGB(128, 128, 128)     ;Gray (Server)
PlayerColor(1) = RGB(255, 0, 0)         ;Red
PlayerColor(2) = RGB(0, 255, 0)         ;Green
PlayerColor(3) = RGB(128, 128, 255)     ;Light Blue
PlayerColor(4) = RGB(255, 255, 0)       ;Yellow

; -------------------------------------------------------------------------------
;Network messages
Structure NetworkMessage
  Owner.s
  Message.s
EndStructure

; -------------------------------------------------------------------------------
Structure NetworkServer
  ServerID.i
  ServerName$
  Seed.l
  List NetworkMessageList.NetworkMessage()
  List ClientList.LabyClient()            ;List of everyone connected (host-side)
EndStructure

Global NewList NetworkPlayerList.LabyNetworkPlayer()     ;List of player on the server
Global NetStatus.b
Global NetworkNickname$                                   ;What are we called in network games?
Global DisconnectFromServer.b                             ;Request disconnect?

; -------------------------------------------------------------------------------
;Server
Global ServerMode.b
Global Server.NetworkServer

;For sending packets
Global *SendNetworkBuffer
Global SendPacketSize.w

;For reading packets
Global *ReadNetworkBuffer
Global PacketBytesRead.w

;Mutex for multithreading
Global ConnectionListMutex
Global SendPacketMutex

; -------------------------------------------------------------------------------
;Network packets should look something like this:
;LENGTH IN BYTES        (2 bytes)
;PACKET HEADER          (1 byte)
;PAYLOAD                (up to 2045 bytes, specified by LENGTH)


;The Network Packet headers
Enumeration
  ;General purpose packets
  #Network_General_Message                      ;Network message
  #Network_General_Ping                         ;Ping packet
  
  ;Server-side packets
  #Network_Host_ServerUpdate                    ;Synchronize server and client
  #Network_Host_Disconnect                      ;Disconnect signal from host
  #Network_Host_TemplateUpdate                  ;One of the players has changed character template
  #Network_Host_UpdatePlayerList                ;Tell all clients who is currently on the server
  
  ;Client-side packets
  #Network_Client_ConnectToServer               ;We are connecting to a server
  #Network_Client_RequestPlayerStatus           ;We want to change a game mode
  #Network_Client_RequestTemplate               ;Ask if this can be our new character template
EndEnumeration

; -------------------------------------------------------------------------------
Enumeration
  #NETSTATUS_CONNECTING                         ;Player is connecting to server
  #NETSTATUS_LOBBY                              ;Player is in lobby
  #NETSTATUS_READY                              ;Player is ready to go!
  #NETSTATUS_SELECT_CHARACTER                   ;Player is selecting character
  #NETSTATUS_LOADING_GAME                       ;Player is initializing game
EndEnumeration

; -------------------------------------------------------------------------------
;Initializes all networking systems
Procedure.b InitializeNetworking()
  
  ;Initialize network
  If Not InitNetwork()
    ProcedureReturn #False
  EndIf
    
  ;Allocate memory for a network buffer (2048 is max bytes for UDP packet)
  *SendNetworkBuffer = AllocateMemory(2048)
  If Not *SendNetworkBuffer
    ProcedureReturn #False
  EndIf
  
  ;All is good
  LOG_INFO("Network initialized!")
  NetworkInitialized = #True
  NetworkNickname$ = Hostname()
  ConnectionListMutex = CreateMutex()
  SendPacketMutex = CreateMutex()
  ProcedureReturn #True
EndProcedure


; -------------------------------------------------------------------------------
;Adds an network message to the local buffer
Procedure AddNetworkMessage( Message$, Owner$ )
  AddElement( Server\NetworkMessageList() )
  Server\NetworkMessageList()\Message =  Message$
  Server\NetworkMessageList()\Owner = Owner$
  something_changed = #True
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketAddByte(Byte.b)  
  PokeB(*SendNetworkBuffer+SendPacketSize, Byte)
  SendPacketSize + 1
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketAddWord(Word.w)  
  PokeB(*SendNetworkBuffer+SendPacketSize, Word)
  SendPacketSize + 2
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketAddLong(Long.l)  
  PokeL(*SendNetworkBuffer+SendPacketSize, Long)
  SendPacketSize + 4
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketAddString(String$)
  PokeS(*SendNetworkBuffer+SendPacketSize, String$, #PB_Default, #PB_Ascii)
  SendPacketSize + Len(String$) + 1
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketOpenRead(ConnectionID.i)
  Protected PacketLength.w
  Protected BytesRead.w
  Protected PacketHeader.b
  
  *ReadNetworkBuffer = AllocateMemory(2048)   ;2048 is max size for a UDP packet
  
  ;Open packet header (TODO: make sure whole header is read)
  BytesRead + ReceiveNetworkData(ConnectionID, *ReadNetworkBuffer+BytesRead, 2)
  PacketLength = PeekW(*ReadNetworkBuffer)
  BytesRead + ReceiveNetworkData(ConnectionID, *ReadNetworkBuffer+BytesRead, 1)
  PacketHeader = PeekB (*ReadNetworkBuffer+2)
  
  ;Now read the whole incoming packet (TODO: timeout)
  While BytesRead < PacketLength
    BytesRead + ReceiveNetworkData(ConnectionID, *ReadNetworkBuffer+BytesRead, PacketLength-BytesRead)
    
    ;Nope, wait and read more
    Delay(1)
  Wend
  
  ;2 bytes for length + 1 byte for header
  PacketBytesRead = 3
  
  ;Read the header byte and figure out what this is
  ProcedureReturn PacketHeader
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure PacketStopRead()
  FreeMemory(*ReadNetworkBuffer)
  PacketBytesRead = 0
EndProcedure

; -------------------------------------------------------------------------------
Procedure.s PacketReadString()
  Protected String$ = PeekS(*ReadNetworkBuffer + PacketBytesRead)
  PacketBytesRead + Len(String$) + 1
  ProcedureReturn String$
EndProcedure

; -------------------------------------------------------------------------------
Procedure.l PacketReadLong()
  Protected Long.l = PeekL(*ReadNetworkBuffer + PacketBytesRead)
  PacketBytesRead + 4
  ProcedureReturn Long
EndProcedure

; -------------------------------------------------------------------------------
Procedure.b PacketReadByte()
  Protected Byte.b = PeekB(*ReadNetworkBuffer + PacketBytesRead)
  PacketBytesRead + 1
  ProcedureReturn Byte
EndProcedure

; -------------------------------------------------------------------------------
Procedure.w PacketReadWord()
  Protected Word.w = PeekW(*ReadNetworkBuffer + PacketBytesRead)
  PacketBytesRead + 2
  ProcedureReturn Word
EndProcedure

; -------------------------------------------------------------------------------
Procedure CreatePacket( PacketHeader.b )
  
  ;Create package
  LockMutex(SendPacketMutex)
  *SendNetworkBuffer = AllocateMemory(2048)   ;2048 is max UDP packet size  
  
  ;Reserve first 2 bytes for total packet length
  SendPacketSize + 2

  ;Stamp header
  PacketAddByte(PacketHeader)
    
EndProcedure

; -------------------------------------------------------------------------------
Procedure SendPacket( ConnectionID.i = #PB_Default )
  
  ;Add packet length
  PokeW(*SendNetworkBuffer, SendPacketSize)
  
  ;Send packet over the network
  If ConnectionID = #PB_Default
    
    ;Broadcast packet to all clients
    If ServerMode      
      ForEach Server\ClientList()
        SendNetworkData( Server\ClientList()\ConnectionID, *SendNetworkBuffer, SendPacketSize )
      Next
        
    ;Send packet to host
    Else
      SendNetworkData( Server\ServerID, *SendNetworkBuffer, SendPacketSize )  
    EndIf
    
  Else
    ;Send packet to a single peer
    SendNetworkData( ConnectionID, *SendNetworkBuffer, SendPacketSize )
  EndIf
  
  LOG_DEBUG("Send packet of byesize: " + Str(SendPacketSize))
  
  ;Finished with this packet
  SendPacketSize = 0
  FreeMemory(*SendNetworkBuffer)
  UnlockMutex(SendPacketMutex)
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure SendNetworkMessage( Message$, Owner$ = "" )
  
  ;Build packet
  CreatePacket(#Network_General_Message)
    PacketAddString(Message$)
    PacketAddString(Owner$)
  SendPacket()
  
  ;Add message to our buffer if we are the server
  If ServerMode
    AddNetworkMessage( Message$, Owner$ )
  EndIf
  
EndProcedure

; -------------------------------------------------------------------------------
Procedure SendPing( ConnectionID.i )
  CreatePacket(#Network_General_Ping)
  SendPacket(ConnectionID)
EndProcedure

; -------------------------------------------------------------------------------
Procedure.s GetPlayerStatus( NetStatus.b )
  
  Select NetStatus
    Case #NETSTATUS_LOADING_GAME
      ProcedureReturn "Loading game"
    Case #NETSTATUS_LOBBY
      ProcedureReturn "Lobby"
    Case #NETSTATUS_READY
      ProcedureReturn "Ready!"
    Case #NETSTATUS_SELECT_CHARACTER
      ProcedureReturn "Creating character"
  EndSelect
  
  ProcedureReturn "???"
EndProcedure

; -------------------------------------------------------------------------------
;Gets the color from the specified player
Procedure.l GetPlayerColor( Name$ )
  Protected Index.b = 1
  
  ForEach NetworkPlayerList()
    If NetworkPlayerList()\Name = Name$
      If ServerMode
        ProcedureReturn PlayerColor(Index)
      Else
        ProcedureReturn PlayerColor(Index)
      EndIf
    EndIf
    Index + 1
  Next
  
  ;gray color (for players that have left the game)
  ProcedureReturn RGB(128, 128, 128)
EndProcedure

; -------------------------------------------------------------------------------
Procedure LobbyScreen( PortNumber.l, IP$ = "" )
  Protected NewList IPList.i()
  Protected Quit.b
  Protected CurrentMessage$
  
  ;Startup message
  If ServerMode
    AddNetworkMessage( FormatDate ( "%hh:%ii:%ss - " , Date () )  + "Create Server" + "...", "" )
  EndIf
  
  ;Get list of all ip's
  If IP$ = ""
    ExamineIPAddresses()
    Repeat
      Protected IP = NextIPAddress()
      If IP
        AddElement(IPList())
        IPList() = IP
      EndIf
    Until Not IP
  EndIf
  
  Repeat
   If Not ReadInput() : Continue : EndIf
    
    ;Edit message?
    CurrentMessage$ = keyboard_string(CurrentMessage$, #True)
    
    ; #PB_Key_Return
    If used_keys(2)\pressed And used_keys(2)\wait_release = 0 And CurrentMessage$ <> ""
       used_keys(2)\wait_release = 1
       
       ;send message
       SendNetworkMessage( CurrentMessage$, NetworkNickname$ )
       CurrentMessage$ = ""
    EndIf
    
    If something_changed
      LockMutex(ConnectionListMutex)
      ClearScreen(0)
      draw_plain_frame()
      
      ;Draw title
      MyDrawText(320, 25, GetString("MESSAGE_0130") + Server\ServerName$, RGB(255,255,255), 0, #ALIGN_CENTER)

      ;Draw IP addresses
      MyDrawText( 450, 80, GetString("MESSAGE_0131"), RGB(255, 255, 255) )
      If IP$ <> ""
        MyDrawText( 450, 100, IP$, RGB(255, 255, 255) )
      Else
        Protected y.w = 100
        ForEach IPList()
          MyDrawText( 450, y, IPString(IPList()), RGB(255, 255, 255) )
          y + 20
        Next
      EndIf
      
      ;Draw port number
      MyDrawText( 250, 80, "Port Number: " + Str(PortNumber), RGB(255, 255, 255) )
      
      ; Okay Button 
      If ServerMode
        DoButton(#BUTTON_OK, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_Return)
      EndIf
      
      ;Abort button (#PB_Key_Escape)
      If DoButton(#BUTTON_ABORT, 20, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_Escape)
        Quit = #True
      EndIf
      
      ;Draw players
      MyDrawText( 50, 100, GetString("MESSAGE_0132"), RGB(255, 255, 255) )
      MyDrawText( 270, 100, "PING", RGB(255, 255, 255) )
      Protected i.w
      For i = 1 To 4
        MyDrawText( 50, 100 + i*30, Str(i) + ".", RGB(255, 255, 255) )
      Next 
      i = 1
    
      ForEach NetworkPlayerList()
        Protected Ping$
        Protected Color.l = PlayerColor(i)
        
        ;Draw player name
        MyDrawText( 70, 100 + i*30, NetworkPlayerList()\Name, PlayerColor(i) )
        
        ;First player is always the host
        If i = 1
          Ping$ = "Host"
        Else          
          Ping$ = Str(NetworkPlayerList()\Ping)
        EndIf
        
        ;Draw player ping
        MyDrawText( 270, 100 + i*30, Ping$, Color )
        
        ;Draw player status
        MyDrawText( 370, 100 + i*30, GetPlayerStatus(NetworkPlayerList()\PlayerStatus), Color )
        
        ;Draw character
        MyDrawText( 470, 100 + i*30, "Character", Color )
        
        ClipSprite(#SPRITE_TILESET_CHARACTER, 4*32*2, NetworkPlayerList()\Icon*32-32, 32, 32)
        DisplaySprite(#SPRITE_TILESET_CHARACTER, 456, 100 + i*30)
        
        i + 1
      Next
        
      
      ;Draw chatbox
      ClipSprite(#SPRITE_RAHMEN_OBEN2, 0, 0, 640, 17)
      DisplayTransparentSprite(#SPRITE_RAHMEN_OBEN2, 0, 250)   
      ClipSprite(#SPRITE_RAHMEN_UNTEN2, 0, 0, 640, 17)
      DisplayTransparentSprite(#SPRITE_RAHMEN_UNTEN2, 0, 400)
      
      ;Draw messages in chatbox
      i = 0
      If ListSize(Server\NetworkMessageList()) < 6
        ResetList( Server\NetworkMessageList() )
      Else
        SelectElement( Server\NetworkMessageList(), ListSize(Server\NetworkMessageList()) - 6 )
      EndIf
      
      While NextElement( Server\NetworkMessageList() )
        
        ;Server message
        If Server\NetworkMessageList()\Owner = ""
          Protected Message$ = Server\NetworkMessageList()\Message
          MyDrawText( 20, 270 + i * 20, Server\NetworkMessageList()\Message, RGB(50, 50, 255) )
        
        ;Player Message
        Else
          MyDrawText( 20, 270 + i * 20, Server\NetworkMessageList()\Owner + ": ", GetPlayerColor( Server\NetworkMessageList()\Owner ) ) 
          MyDrawText( 20 + MyTextWidth(Server\NetworkMessageList()\Owner + ": "), 270 + i * 20, Server\NetworkMessageList()\Message, RGB(255, 255, 255) )
        EndIf
      
         i + 1
         
         ;Allow up to 6 messages to be displayed at the same time
         If i = 6
           Break
         EndIf

      Wend
      
      MyDrawText( 140, #POS_NAME_EXIT_BUTTON_Y, "SEND MESSAGE: ", RGB(255, 80, 80) )
      MyDrawText( 140, #POS_NAME_EXIT_BUTTON_Y+20, CurrentMessage$ + "_", RGB(255, 255, 255) )
      
      end_screen()
      UnlockMutex(ConnectionListMutex)
    EndIf

  Until Quit Or DisconnectFromServer
  
  
  ;Start the game
  If ActiveNetworkGame
    ;Begin the actual game
    
    ;If we reach this, they have aborted
    Quit = #True
  EndIf
  
  ;Disconnect from server
  If Quit 
    If ServerMode
      ;Stop the server
      ServerMode = #False
    Else
      ;Disconnect from server
      DisconnectFromServer = #True
    EndIf
  EndIf
  
EndProcedure


; -------------------------------------------------------------------------------
;Network Screen
Procedure NetworkScreen()
  Protected Quit.b, over_okaybutton.b, over_abortbutton.b
  Protected edit_portnumber.b, edit_nickname.b, i.w, j.w
  Protected over_portnumber.b, over_TCP.b, over_UDP.b
  
  ;The IP4 format
  #NUMBER_OF_IP_FIELDS = 3
  
  Protected Dim edit_IP.b(#NUMBER_OF_IP_FIELDS)
  Protected Dim IPField.w(#NUMBER_OF_IP_FIELDS)
  
  Static IP.i
  Static PortNumber.l = #DEFAULT_PORT_NUMBER
  Static networkMode.b = #PB_Network_TCP
  
  ;DEBUG
  IP = MakeIPAddress(10, 0, 0, 132)
  ;DEBUG END
  
  Repeat
   If Not ReadInput() : Continue : EndIf
    
    ;Edit port?
    If edit_portnumber
      PortNumber = Limit(Val( keyboard_string(Str(PortNumber), 0) ), 0, 65535)
    EndIf
    
    ;Edit nickname?
    If edit_nickname
      NetworkNickname$ = Left( keyboard_string(NetworkNickname$, 0), 10 )
    EndIf
    
    ;Get IP Fields
    For i = 0 To #NUMBER_OF_IP_FIELDS
      IPField(i) = IPAddressField(IP, i)
    Next
    
    ;Edit IP?
    For i = 0 To #NUMBER_OF_IP_FIELDS
      If edit_IP(i)
        IPField(i) = Limit(Val( keyboard_string(Str(IPAddressField(IP, i)), 0) ), 0, 255)
        IP = MakeIPAddress( IPField(0), IPField(1), IPField(2), IPField(3) )
      EndIf
    Next
    
    
    ;Clear selection macro
    Macro ClearSelection()
      edit_portnumber = #False
      edit_nickname = #False
      For j = 0 To 3
        edit_IP(j) = #False
      Next
    EndMacro
    
    ;Check if mouse over the okay button
    over_okaybutton = #False
    If MouseInput\x > #POS_NAME_EXIT_BUTTON_X And MouseInput\x < #POS_NAME_EXIT_BUTTON_X + 90
      If MouseInput\y > #POS_NAME_EXIT_BUTTON_Y And MouseInput\y < #POS_NAME_EXIT_BUTTON_Y + 32
        over_okaybutton = #True
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True 
          If JoinLostLabyrinthServer( IPString(IP), PortNumber )
            LobbyScreen(PortNumber, IPString(IP))
            ProcedureReturn
          EndIf
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse over the abort button
    over_abortbutton = #False
    If MouseInput\x > 20 And MouseInput\x < 110
      If MouseInput\y > #POS_NAME_EXIT_BUTTON_Y And MouseInput\y < #POS_NAME_EXIT_BUTTON_Y + 32
        over_abortbutton = #True
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          Quit = #True
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over port number
    over_portnumber = #False
    If MouseInput\x > 235 And MouseInput\x < 235+160
      If MouseInput\y > 160 And MouseInput\y < 160 + 20
        over_portnumber = #True
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          ClearSelection()
          edit_portnumber = #True
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over TCP
    over_TCP = #False
    If MouseInput\x > 235 And MouseInput\x < 235+80
      If MouseInput\y > 200 And MouseInput\y < 200 + 20
        over_TCP = #True
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          networkMode = #PB_Network_TCP
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over UDP
    over_UDP = #False
    If MouseInput\x > 325 And MouseInput\x < 325+80
      If MouseInput\y > 200 And MouseInput\y < 200 + 20
        over_UDP = #True
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          networkMode = #PB_Network_UDP
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over IP field
    For i = 0 To #NUMBER_OF_IP_FIELDS
      If MouseInput\x > 245 + i*50 And MouseInput\x < 245+40 + i*50
        If MouseInput\y > 120 And MouseInput\y < 120 + 20
          If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
            MouseInput\LeftButton_wait_release = #True
            ClearSelection()
            edit_IP( i ) = #True
          EndIf
        EndIf
      EndIf
    Next
    
        
    ;Check if mouse is over nickname
    If MouseInput\x > 235 And MouseInput\x < 235+160
      If MouseInput\y > 240 And MouseInput\y < 240 + 20
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          ClearSelection()
          edit_nickname = #True
        EndIf
      EndIf
    EndIf
    
    If something_changed
      ClearScreen(0)
      draw_plain_frame()
      
      ;Draw title
      MyDrawText(320-MyTextWidth("Join Game")/2, 25, "Join Game", RGB(255,255,255))
      
      MyDrawText(60, 120, "IP Address or Hostname: ")
      MyDrawText(60, 160, "Server Port: ")
      MyDrawText(60, 200, "Network Protocol: ")
      MyDrawText(60, 240, "Nickname: ")
      
      StartDrawing( ScreenOutput() )
        ;IP
        Box( 240, 120, 40, 20, RGB(64, 64, 64) )
        Box( 290, 120, 40, 20, RGB(64, 64, 64) )
        Box( 340, 120, 40, 20, RGB(64, 64, 64) )
        Box( 390, 120, 40, 20, RGB(64, 64, 64) )
        
        ;Port
        Box( 235, 160, 100, 20, RGB(64, 64, 64) )
        
        ;Protocol
        If networkMode = #PB_Network_TCP
          Box( 235, 200, 80, 20, RGB(64, 64, 128) )
        Else
          Box( 325, 200, 80, 20, RGB(64, 64, 128) )
        EndIf
        
        ;Nickname
        Box( 235, 240, 100, 20, RGB(64, 64, 64) )
      StopDrawing()
      
      ;Draw IP
      MyFrontColor( RGB(255, 255, 255) )
      For i = 0 To 3
        MyDrawText( 245 + i*50, 120, Str(IPAddressField(IP, i))) 
        If i <> 3
          MyDrawText(283 + i*50, 120, ".")
        EndIf
      Next
      
      For i = 0 To #NUMBER_OF_IP_FIELDS
        If edit_IP(i)
          MyDrawText( 245+MyTextWidth(Str(IPAddressField(IP, i))) + i*50, 120, "_")
        EndIf
      Next
      
      ;Port number
      MyDrawText( 235, 160, Str(PortNumber))
      If edit_portnumber
        MyDrawText( 235+MyTextWidth(Str(PortNumber)), 160, "_")
      EndIf
      
      ;Network mode
      MyDrawText( 260, 200, "TCP")
      MyDrawText( 350, 200, "UDP")
      
      ;Nickname
      MyDrawText( 235, 240, NetworkNickname$)
      If edit_nickname
        MyDrawText( 235+MyTextWidth(NetworkNickname$), 240, "_")
      EndIf
      
      ; Okay Button 
      If over_okaybutton
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS2, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS2, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y)
      
      ;Abort button
      If over_abortbutton
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 0, 87, 32)
      Else
        ClipSprite(#SPRITE_TILESET_BUTTONS3, 0, 31, 87, 32)
      EndIf
      DisplayTransparentSprite(#SPRITE_TILESET_BUTTONS3, 20, #POS_NAME_EXIT_BUTTON_Y)
      
      end_screen()
    EndIf

  Until Quit
  
  
EndProcedure


; -------------------------------------------------------------------------------
Procedure ServerScreen()
  Protected NewList IPList.i()
  Protected Quit.b
  Protected edit_portnumber.b = #False
  Protected edit_nickname.b = #False
  Protected y.w
  
  Static NetworkMode.b = #PB_Network_TCP
  Static PortNumber = #DEFAULT_PORT_NUMBER
  
  ;Get list of all ip's
  ExamineIPAddresses()
  Repeat
    Protected IP.l = NextIPAddress()
    If IP
      AddElement(IPList())
      IPList() = IP
    EndIf
  Until Not IP
    
  Repeat
   If Not ReadInput() : Continue : EndIf
    
    ;Edit port?
    If edit_portnumber
      PortNumber = Limit(Val( keyboard_string(Str(PortNumber), 0) ), 0, 65535)
    EndIf
        
    ;Edit nickname?
    If edit_nickname
      NetworkNickname$ = Left( keyboard_string(NetworkNickname$, 0), 10 )
    EndIf
        
    ;Check if mouse is over port number
    If MouseInput\x > 235 And MouseInput\x < 235+160
      If MouseInput\y > 160 And MouseInput\y < 160 + 20
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          edit_portnumber = #True
          edit_nickname = #False
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over TCP
    If MouseInput\x > 235 And MouseInput\x < 235+80
      If MouseInput\y > 200 And MouseInput\y < 200 + 20
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          networkMode = #PB_Network_TCP
        EndIf
      EndIf
    EndIf
    
    ;Check if mouse is over UDP
    If MouseInput\x > 325 And MouseInput\x < 325+80
      If MouseInput\y > 200 And MouseInput\y < 200 + 20
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          networkMode = #PB_Network_UDP
        EndIf
      EndIf
    EndIf
    
      
    ;Check if mouse is over nickname
    If MouseInput\x > 235 And MouseInput\x < 235+160
      If MouseInput\y > 240 And MouseInput\y < 240 + 20
        If MouseInput\LeftButton And Not MouseInput\LeftButton_wait_release
          MouseInput\LeftButton_wait_release = #True
          edit_portnumber = #False
          edit_nickname = #True
        EndIf
      EndIf
    EndIf
    
    If something_changed
      ClearScreen(0)
      draw_plain_frame()
      
     ;Check if mouse over the okay button
      If DoButton(#BUTTON_OK, #POS_NAME_EXIT_BUTTON_X, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_Return )
        LoadingScreen("Creating server...")
        If CreateLostLabyrinthServer( PortNumber, NetworkMode )
          LobbyScreen(PortNumber)
          ProcedureReturn
        EndIf
      EndIf
      
      ;Check if mouse over the abort button
      If DoButton(#BUTTON_ABORT, 20, #POS_NAME_EXIT_BUTTON_Y, #PB_Key_Escape )
        Quit = #True
      EndIf
     
      ;Draw title
      MyDrawText(320-MyTextWidth("Create Game")/2, 25, "Create Game", RGB(255,255,255))
      
      ;Host Name
      MyDrawText( 200, 80, "Hostname: " + Hostname() )

      ;Draw IP addresses
      MyDrawText( 50, 80, "IP Address:", RGB(255, 255, 255) )
      y = 100
      ForEach IPList()
        MyDrawText( 50, y, IPString(IPList()), RGB(255, 255, 255) )
        y + 20
      Next
      
      MyDrawText(60, 160, "Server Port: ")
      MyDrawText(60, 200, "Network Protocol: ")
      MyDrawText(60, 240, "Nickname: ")
      
      StartDrawing( ScreenOutput() )        
        ;Port
        Box( 235, 160, 100, 20, RGB(64, 64, 64) )
        
        ;Protocol
        If networkMode = #PB_Network_TCP
          Box( 235, 200, 80, 20, RGB(64, 64, 128) )
        Else
          Box( 325, 200, 80, 20, RGB(64, 64, 128) )
        EndIf
        
        ;Nickname
        Box( 235, 240, 100, 20, RGB(64, 64, 64) )
      StopDrawing()
            
      ;Port number
      MyDrawText( 235, 160, Str(PortNumber))
      If edit_portnumber
        MyDrawText( 235+MyTextWidth(Str(PortNumber)), 160, "_")
      EndIf
      
      ;Network mode
      MyDrawText( 260, 200, "TCP")
      MyDrawText( 350, 200, "UDP")
            
      ;Nickname
      MyDrawText( 235, 240, NetworkNickname$)
      If edit_nickname
        MyDrawText( 235+MyTextWidth(NetworkNickname$), 240, "_")
      EndIf
            
      end_screen()
    EndIf

  Until Quit
  
EndProcedure


; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 280
; FirstLine = 278
; Folding = ----
; EnableXP