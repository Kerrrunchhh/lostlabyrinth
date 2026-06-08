;
; ------------------------------------------------------------
;
;   conversation.pbi
;   Routines to talk to npc's
;
; ------------------------------------------------------------
;

Procedure create_xml_for_npcs()

  Define XMLID.i
  Define RootNode.i
  Define Node.i
  XMLID = CreateXML(#PB_Any)

  ;RootNode = CreateXMLNode(RootXMLNode(XMLID),"Rootname") ;new PB
  RootNode = CreateXMLNode(RootXMLNode(XMLID)) ;old PB
  SetXMLNodeName(RootNode, "Do you want to repair your items?") 

  ; Create first xml node (in main node)
  ;Node = CreateXMLNode(RootNode,"node_1") ;new PB
  Node = CreateXMLNode(RootNode) ;old PB
  SetXMLNodeName(Node, "Answer 1")               ;Name of this option
  SetXMLAttribute(Node, "language", "2")         ;What kind of language is this?
  SetXMLAttribute(Node, "returnvalue", "1")      ;What should the dialouge return to the program after this option has been selected?
  SetXMLNodeText(Node, "Yes please!")            ;Text that should be displayed in-game

  ; Create second xml node (in main node)
  ;Node = CreateXMLNode(RootNode,"node_2") 
  Node = CreateXMLNode(RootNode) 
  SetXMLNodeName(Node, "Answer 2")              ;Name of this option
  SetXMLAttribute(Node, "language", "1")        ;What kind of language is this?
  SetXMLAttribute(Node, "returnvalue", "0")     ;What should the dialouge return to the program after this option has been selected?
  SetXMLNodeText(Node, "No thank you")          ;Text that should be displayed in-game

  ; Save the xml tree into a xml file
  SaveXML(XMLID, "blacksmith.xml")

EndProcedure

; --------------------------------------------------------------------------------------------

Procedure talk_to_npc()
  

EndProcedure



; ------------------------------------------------------------
;IDEA NUMBER 1
;Nr: Position in linked list
;Type: 1=Question, 2=Answer, 3=End, 4=Trigger
;Farther: Pointer to node
;Disappears: When clicked once never been shown again
;Content: Text to write to the screen

;Nr      Type    Father  Disappears?     Content
;100     1       0       #False          "Do you want to help me?"
;101     2       100     #False          "Yes, I would like to help"
;102     2       100     #False          "No, I think thats too dangerous"
;103     1       0       #False          "Is there anything else I could do for you?"
;104     2       103     #False          "Tell me about the old continent"
;105     2       103     #False          "I have to go"
;106     1       104     #True           "Its really nice there"
;107     3       105     #False          ""



; ------------------------------------------------------------
;IDEA NUMBER 2
;Every thing the NPC says starts with a ConversationNode. Each ConversationNode has a list
;of items the player can respond with (PlayerAnswer). Every PlayerAnswer results in a new
;ConversationNode or #Null if the conversation has ended. Every PlayerAnswer can contain a trigger
;or some sort of ID value
;Structure ConversationNode
;  Satement.s[#NR_OF_LANGUAGES]     ;What the NPC says
;  List Answer.PlayerAnswer()       ;What the player can respond with
;EndStructure

;Structure PlayerAnswer
;  Satement.s[#NR_OF_LANGUAGES]
;  DoTrigger.b                      ;Handle trigger stuff here
;  ReturnValue.w                    ;Program gets this value, could be unique ID number for example for option selected
;  *Child.ConversationNode          ;What NPC responds to this option (#Null if end dialouge)
;EndStructure
; IDE Options = PureBasic 5.22 LTS (Linux - x64)
; CursorPosition = 17
; FirstLine = 1
; Folding = -
; EnableXP