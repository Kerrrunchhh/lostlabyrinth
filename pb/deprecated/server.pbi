; -------------------------------------------------------------------------------
;Send character template data to all players
Procedure SendTemplateUpdate( ClientID.i )
  Protected i.w
  
  ;Find out who we are dealing with
  ForEach Server\ClientList()
    If Server\ClientList()\ConnectionID = ClientID
      Break
    EndIf
  Next
  
  ForEach NetworkPlayerList()
    If NetworkPlayerList()\ID = Server\ClientList()\ID
      Break
    EndIf
  Next
  
  ;Are they currently in character generation screen?
  If Server\ClientList()\PlayerStatus <> #NETSTATUS_SELECT_CHARACTER
    ProcedureReturn
  EndIf
  
  CreatePacket(#Network_Host_TemplateUpdate)
    PacketAddWord(NetworkPlayerList()\ID)
    PacketAddByte(NetworkPlayerList()\Icon)
  SendPacket()

  ;This player is now finished with character creation
  Server\ClientList()\PlayerStatus = #NETSTATUS_LOBBY
  
EndProcedure

  ; -------------------------------------------------------------------------------
;Synchronize server with clients
Procedure SendServerData()
    
  ;Update the network player list on the server first
  ForEach Server\ClientList()
    ForEach NetworkPlayerList()
      If NetworkPlayerList()\ID = Server\ClientList()\ID
        NetworkPlayerList()\Ping = ElapsedMilliseconds() - Server\ClientList()\LastContact
        NetworkPlayerList()\PlayerStatus = Server\ClientList()\PlayerStatus
        Break
      EndIf
    Next
  Next
  
  ;Send new updated data to each client
  CreatePacket(#Network_Host_ServerUpdate)
    
    PacketAddByte( ListSize(NetworkPlayerList()) )
    ForEach NetworkPlayerList()
      PacketAddWord( NetworkPlayerList()\ID )      
      PacketAddLong( NetworkPlayerList()\Ping )
      PacketAddByte( NetworkPlayerList()\PlayerStatus )
    Next
      
  SendPacket()
    
EndProcedure

; -------------------------------------------------------------------------------
;Tell players who are connected to server and what their names are
Procedure SendPlayerList()
  
  CreatePacket(#Network_Host_UpdatePlayerList)
    PacketAddByte( ListSize(NetworkPlayerList()) )
    ForEach NetworkPlayerList()
      PacketAddWord( NetworkPlayerList()\ID )      
      PacketAddString( NetworkPlayerList()\Name )
      PacketAddByte( NetworkPlayerList()\PlayerStatus )
    Next  
  SendPacket()
    
EndProcedure

; -------------------------------------------------------------------------------
Procedure DisconnectClient( ClientID.i, Reason$, ClientDisconnected.b = #False )
  Protected Name$ = "Client"
  LOG_INFO("Sending disconnect signal to client: " + Reason$)
  
  If Not ClientDisconnected
    ;Send one last packet telling client why they are disconnected
    CreatePacket(#Network_Host_Disconnect)
      PacketAddString(Reason$)
    SendPacket(ClientID)
      
    ;Do actual disconnect
    CloseNetworkConnection(ClientID)
  EndIf
    
  ;Remove him from the client list if needed
  ForEach Server\ClientList()
    If Server\ClientList()\ConnectionID = ClientID
      
      ForEach NetworkPlayerList()
        If Server\ClientList()\ID = NetworkPlayerList()\ID
          Name$ = NetworkPlayerList()\Name
          DeleteElement(NetworkPlayerList())
          Break
        EndIf
      Next      
      DeleteElement(Server\ClientList())
      
      ;Notify others what happened
      SendNetworkMessage( Name$ + " has disconnected: " + Reason$ )
      Break
    EndIf
  Next    
  
EndProcedure

; -------------------------------------------------------------------------------
;Reads and handles incoming network data
Procedure ServerReadNetworkData( ConnectionID.i )
  Protected PacketHeader.b, i.w
  
  ;Reset ping to this player
  ForEach Server\ClientList()
    If Server\ClientList()\ConnectionID = ConnectionID
      Server\ClientList()\LastContact = ElapsedMilliseconds()
      Break
    EndIf
  Next
  
  ;Read the header byte and figure out what this is
  PacketHeader = PacketOpenRead(ConnectionID)
  Select PacketHeader
                  
    ;Client responded to a ping
    Case #Network_General_Ping
      ForEach Server\ClientList()
        If Server\ClientList()\ConnectionID = ConnectionID
          Server\ClientList()\PingSent = #False
          Break
        EndIf
      Next
  
    ;We have recieved a message
    Case #Network_General_Message
      Protected Payload$ = PacketReadString()
      Protected Owner$ = PacketReadString()
      
      ;Broadcast incoming message to all clients
      SendNetworkMessage( Payload$, Owner$ )
            
    ;Client is trying to connect to us
    Case #Network_Client_ConnectToServer
      Protected Error$
      Protected Nickname$
    
      ;Check if game version matches
      If PacketReadString() <> #LASTCHANGE
        Error$ = "Incorrect game version"        
      EndIf  
      
      ;Check if both use Extended Version
      If PacketReadByte() <> #EXTENDED_VERSION
        Error$ = "Extended Version mismatch"
      EndIf
      
      ;Check if monster checksum matches
      If PacketReadLong() <> CRC32FileFingerprint("checksum.dat")
        Error$ = "Checksum mismatch (modified monster folder?)"
      EndIf        
    
      ;Check if nickname is OK
      Nickname$ = PacketReadString()      
      ForEach NetworkPlayerList()
        If Nickname$ = NetworkPlayerList()\Name
          Error$ = "Duplicate nickname (please change your nickname)"
        EndIf
      Next
                    
      ;No room for more!
      If ListSize( Server\ClientList() ) >= 4
        Error$ = "Server is full!"
      EndIf

      ;Disconnect client if something went wrong
      If Error$ <> ""
        DisconnectClient(ConnectionID, Error$)
      Else
      
        ;Iterate until we find our player
        ForEach Server\ClientList()
          If ConnectionID = Server\ClientList()\ConnectionID
            Break
          EndIf
        Next
      
        ;Update player name
        ForEach NetworkPlayerList()
          If Server\ClientList()\ID = NetworkPlayerList()\ID
            NetworkPlayerList()\Name = Nickname$
          EndIf
        Next
        
        ;Player is now connected to server
        Server\ClientList()\PlayerStatus = #NETSTATUS_LOBBY
        
        ;Notify all clients
        SendNetworkMessage("Player " + Nickname$ + " has connected...")          
      EndIf
      
    ;Client is requesting a screen change
    Case #Network_Client_RequestPlayerStatus
      Protected NewNetStatus.b, ChangeIsOK.b
      
      ;What do they want?
      NewNetStatus = PacketReadByte()
      
    
      ;Find out who we are talking to
      ForEach Server\ClientList()
        If Server\ClientList()\ConnectionID = ConnectionID
          Break
        EndIf
      Next
      
      ;Disable ready
      If Server\ClientList()\PlayerStatus = #NETSTATUS_READY And NewNetStatus = #NETSTATUS_LOBBY
        ChangeIsOK = #True
      EndIf
      
      ;Enable ready or edit character
      If Server\ClientList()\PlayerStatus = #NETSTATUS_LOBBY And (NewNetStatus = #NETSTATUS_READY Or NewNetStatus = #NETSTATUS_SELECT_CHARACTER)
        ChangeIsOK = #True
      EndIf
              
      ;Is this a valid change?
      If ChangeIsOK
        Server\ClientList()\PlayerStatus = NewNetStatus
      EndIf      
      
    ;Unknown or corrupt package
    Default
      LOG_WARNING("Unknown packet header " + Str(PacketHeader) + " recieved from " + Str(ConnectionID) + "!")
      
  EndSelect
  
  PacketStopRead()
EndProcedure

; -------------------------------------------------------------------------------
Procedure ServerLoop( *Thread )
  Protected ServerUpdateTimeout.l
  Static NextPlayerID.w
  
  ;Server loop
  Repeat
    LockMutex(ConnectionListMutex)
    
    ;Check for player timeouts
    ForEach Server\ClientList()
      Protected Ping.l = ElapsedMilliseconds() - Server\ClientList()\LastContact
      
      ;Timeout? (10 seconds)
      If Ping > 10000
        DisconnectClient(Server\ClientList()\ConnectionID, "Connection lost...")
        Continue
      EndIf
      
      ;Ping update every 500ms
;         If Ping > 500 And Not Server\ConnectionList()\PingSent
;           SendPing(Server\ConnectionList()\ConnectionID)
;           Server\ConnectionList()\PingSent = #True
;         EndIf
      
    Next
    
    ;Synchronize with all connected clients every 200 ms
    If ServerUpdateTimeout-ElapsedMilliseconds() < 0
      SendServerData()
      ServerUpdateTimeout = ElapsedMilliseconds() + 200
      something_changed = #True
    EndIf
        
    ;Handle all server events now
    Repeat
      
      Protected Event.w = NetworkServerEvent()
      If Event        
        Protected ClientID.i = EventClient()
        
        Select Event
            
            ;Someone new has connected to us
          Case #PB_NetworkEvent_Connect
            SendNetworkMessage( "Client " + IPString(GetClientIP(ClientID)) + " is trying to connect..." )
            
            ;Add player to client list
            AddElement(Server\ClientList())
            With Server\ClientList()
              \ConnectionID = ClientID
              \LastContact = ElapsedMilliseconds()
              \PlayerStatus = #NETSTATUS_CONNECTING
              \ID = NextPlayerID
              \PingSent = #False
            EndWith
            NextPlayerID + 1
            
            ;Someone is trying to send us some network data
          Case #PB_NetworkEvent_Data
            ServerReadNetworkData( ClientID )
            
            ;Someone is sending us a file!? We dont want that!
          Case #PB_NetworkEvent_File
            ;Ignore file sending! Simply drop the packet
            
            ;Someone has disconnected from us
          Case #PB_NetworkEvent_Disconnect
            LOG_INFO("Client " + Str(ClientID) +" has closed the connection...")
            DisconnectClient(ClientID, "Client has disconnected.", #True)
            
        EndSelect
      EndIf
      
     Until Not Event
      
    ;Nothing has happened. Wait a little before checking again
    UnlockMutex(ConnectionListMutex)
    Delay(50)
    
  Until Not ServerMode
  
  ;Disconnect all clients
  LockMutex( ConnectionListMutex )
    ForEach Server\ClientList()
      DisconnectClient( Server\ClientList()\ConnectionID, "Host has shutdown the server..." )
    Next
    ClearList(Server\ClientList())
  UnlockMutex( ConnectionListMutex )  
  
  ;Shutdown the server
  ClearList(Server\NetworkMessageList())
  LOG_INFO("Shutting down the server...")
  ActiveNetworkGame = #False
  CloseNetworkServer(Server\ServerID)
  Server\ServerID = #Null
EndProcedure

; -------------------------------------------------------------------------------
;Create new server
Procedure CreateLostLabyrinthServer(Port.l, NetworkMode.b)
  Protected ServerID.i
  Protected i.w
  
  ;Create the server
  ServerID = CreateNetworkServer(#PB_Any, Port, NetworkMode) 
  If ServerID
    ;Enable server mode
    ServerMode = #True
    NetStatus = #NETSTATUS_LOBBY
    
    Server\Seed = ElapsedMilliseconds()
    Server\ServerID = ServerID
    Server\ServerName$ = "My Server"
    
    ;Add ourselves to the player list
    AddElement(NetworkPlayerList())
    NetworkPlayerList()\ID = #PB_Default
    NetworkPlayerList()\PlayerStatus = NetStatus
    NetworkPlayerList()\Name = NetworkNickname$
    
    ;Begin the server loop
    CreateThread( @ServerLoop(), 0 )
  Else
    LOG_WARNING("Can't create the server (port in use ?).")
    ProcedureReturn #False
  EndIf

  ProcedureReturn #True
  
EndProcedure


; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 369
; FirstLine = 316
; Folding = --
; EnableXP