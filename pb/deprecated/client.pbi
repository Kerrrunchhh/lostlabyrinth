

; -------------------------------------------------------------------------------
;Reads and handles incoming network data
Procedure ClientReadNetworkData( HostID.i )
  Protected i.w, PacketHeader.b
  
  ;Read the header byte and figure out what this is
  PacketHeader = PacketOpenRead(HostID)
  Select PacketHeader
      
    ;Host is requesting a ping
    Case #Network_General_Ping
      SendPing(HostID)
      
    ;Server has disconnected us
    Case #Network_Host_Disconnect
      Protected Reason$ = PacketReadString()
      LOG_INFO( "Disconnected from server: " + Reason$ )
      DisconnectFromServer = #True
      
    ;We have recieved a message
    Case #Network_General_Message
      Protected Payload$ = PacketReadString()
      Protected Owner$ = PacketReadString()
      
      ;Server has sent us a new message to buffer
      AddNetworkMessage( Payload$, Owner$ )
     
    ;Synchronize with server update
    Case #Network_Host_ServerUpdate
      ;Find out how many we are to read
      ClearList( NetworkPlayerList() )
      Protected NumberToRead.b = PacketReadByte()
      
      ;Load each player into the list
      For i = 1 To NumberToRead
        AddElement(NetworkPlayerList())
        NetworkPlayerList()\Name = PacketReadString()
        NetworkPlayerList()\Ping = PacketReadLong()
        NetworkPlayerList()\PlayerStatus = PacketReadByte()
        
        ;Is this us?
        If NetworkPlayerList()\Name = NetworkNickname$
          NetStatus = NetworkPlayerList()\PlayerStatus
        EndIf
      Next
      
      ;Misc server data
      Server\ServerName$ = PacketReadString()
      Server\Seed = PacketReadLong()
      
      ;Answer host
      something_changed = #True
      SendPing(HostID)
      
    ;Unknown or corrupt package
    Default
      LOG_WARNING("Unknown packet header " + Str(PacketHeader) + " recieved from host!")
      
  EndSelect
  
  PacketStopRead()
EndProcedure

; -------------------------------------------------------------------------------
Procedure ClientLoop( *Thread )
  
  ;Client loop
  Repeat
    
    Protected Event.w = NetworkClientEvent( Server\ServerID )
    If Event
      LockMutex(ConnectionListMutex)
      
      ;Handle event
      Select Event
          
          ;Server is trying to send us some network data
        Case #PB_NetworkEvent_Data
          ClientReadNetworkData( Server\ServerID )
          
          ;Someone is sending us a file!? We dont want that!
        Case #PB_NetworkEvent_File
          ;Ignore file sending! Simply drop the packet
          
      EndSelect
      
      UnlockMutex(ConnectionListMutex)
    Else
      ;Nothing has happened. Wait a little before checking again
      Delay(50)
    EndIf
    
  Until DisconnectFromServer
  
  ;Disconnect from server
  CloseNetworkConnection( Server\ServerID )
  Server\ServerID = #Null
  Server\ServerName$ = #NULL$
  Server\Seed = 0
  ClearList(NetworkPlayerList())
  ClearList(Server\NetworkMessageList())
  
  ActiveNetworkGame = #False
  LOG_INFO("Disconnected from server...")
EndProcedure


; -------------------------------------------------------------------------------
;Connect to server
Procedure JoinLostLabyrinthServer( Hostname$, Port.l )
  Protected ServerID.i
  Protected Timeout.l
  
  LoadingScreen("Connecting to server...", Hostname$ + " at port " + Str(Port))
  
  LOG_INFO("Attempting to join " + Hostname$ + " at port " + Str(Port))
    
  ;Open connection
  ServerID = OpenNetworkConnection(Hostname$, Port)
  If ServerID
    DisconnectFromServer = #False
    Server\ServerID = ServerID
    NetStatus = #NETSTATUS_CONNECTING
    CreateThread( @ClientLoop(), 0 )
    
    ;Send some info about ourselves that the server requires (we get disconnected if server doesnt get this in time)
    CreatePacket(#Network_Client_ConnectToServer)
      PacketAddString(#LASTCHANGE)                            ;Game version
      PacketAddByte(#EXTENDED_VERSION)                        ;Are we extended version?
      PacketAddLong( CRC32FileFingerprint("checksum.dat") )   ;Monster checksum
      PacketAddString(NetworkNickname$)
    SendPacket()
    
  Else
    LOG_INFO("Server not found.")
    ProcedureReturn #False
  EndIf
  
  ;Wait until we get confirmation or until timeout (10 seconds)
  Timeout = ElapsedMilliseconds()
  Repeat
    Protected Seconds.w = 10 - ((ElapsedMilliseconds()-Timeout)/1000)
    LoadingScreen("Server found! Establishing connection..." + #CRLF$ + "Timeout in " + Str(Seconds) + " seconds")
    
    ;Timeout?
    If Seconds <= 0
      LOG_INFO("No response from server")
      DisconnectFromServer = #True
      ProcedureReturn #False
    EndIf
    
    LabyDelay(1000)
  Until NetStatus = #NETSTATUS_LOBBY
  
  ProcedureReturn #True
EndProcedure

; -------------------------------------------------------------------------------
;Request to change NetStatus. NetStatus determines what screen we are in
Procedure SendNetStatusRequest(NetStatus.b)
  CreatePacket(#Network_Client_RequestPlayerStatus)
    PacketAddByte(NetStatus)
  SendPacket()
EndProcedure

; IDE Options = PureBasic 5.00 Beta 8 (Windows - x64)
; CursorPosition = 148
; FirstLine = 105
; Folding = -
; EnableXP