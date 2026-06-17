global class ACFS_ReconcileTestPlatformEventBatchJob implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{
    
    public String whereClause = '';
    private static Map<String, ACFS_EventCode_FieldMapping__mdt> mapEventCodeFields = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
    private static Map<String, ACFS_EventCode_FieldMapping__mdt> mapEventCodeContainerLocation = new Map<String,ACFS_EventCode_FieldMapping__mdt>();    
    private static Map<String, ACFS_Container_Event_Summary__c> mapContainerEventSummary = new Map<String, ACFS_Container_Event_Summary__c>();
    private static Map<Id, TEST_DATA_Platform_Event_Order_Container__c> mapOfTestRecords = new Map<Id, TEST_DATA_Platform_Event_Order_Container__c>();
    private static List<String> comtracRefIds = new List<String>();
    private static List<String> containerKeys = new List<String>();
    private static List<String> allEventCodes = new List<String>();
    public static String  missingFields = '';
    
    public ACFS_ReconcileTestPlatformEventBatchJob(){      
        this.whereClause =Label.ACFS_TEST_PLATFORM_EVENT;        
    }
    
    //start
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        String soql = '';        
        soql += ' SELECT '+ACFS_Utilities.getAllFields('TEST_DATA_Platform_Event_Order_Container__c');
        soql += ' FROM TEST_DATA_Platform_Event_Order_Container__c ';        
        if(String.isNotBlank(this.whereClause) && !Test.isRunningTest()){
            soql += ' where ' + this.whereClause;
        }  
        
        System.debug('@ACFS_TestPlatformEventBatchJob soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    
    //execute
    global void execute(Database.BatchableContext BC, List<TEST_DATA_Platform_Event_Order_Container__c> scope){
        
        prepareIdList(scope);
        prepareEventCodeMapping();
        mapContainerEventSummary = getContainerSummaryMapping();
        List<TEST_DATA_Platform_Event_Order_Container__c> listOfTestDataToUpdate = checkAvailabilityAndCompare();
        System.debug('@listOfTestDataToUpdate'+ JSON.serialize(listOfTestDataToUpdate));
        if(!listOfTestDataToUpdate.isEmpty()){
            List<Database.SaveResult> saveResultList = Database.update(listOfTestDataToUpdate, false);
            System.debug('@saveResultList'+ saveResultList);
        }
        
        
    }
    
    public static List<TEST_DATA_Platform_Event_Order_Container__c> checkAvailabilityAndCompare(){
        List<TEST_DATA_Platform_Event_Order_Container__c> listOfTestDataToUpdate = new List<TEST_DATA_Platform_Event_Order_Container__c>();
        
        
        for(Id key : mapOfTestRecords.keySet()){
            SObject containerSummary = null;
            if(mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP &&
               String.isNotBlank(mapOfTestRecords.get(key).Comtrac_Ref_Id__c)){
                   containerSummary = mapContainerEventSummary.get(mapOfTestRecords.get(key).Comtrac_Ref_Id__c);
               }
            
            if(mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS &&
               String.isNotBlank(mapOfTestRecords.get(key).Container_Key__c)){
                   containerSummary = mapContainerEventSummary.get(mapOfTestRecords.get(key).Container_Key__c); 
               }            
            
            
            //  try{
            
            TEST_DATA_Platform_Event_Order_Container__c testRecord =  mapOfTestRecords.get(key);
            
            boolean matchOnEventAndMovementCode = (String.isNotBlank(testRecord.Event_Code__c) && String.isNotBlank(testRecord.Movement_Code__c));
            String eventAndMovementCode = (matchOnEventAndMovementCode)? testRecord.Event_Code__c + testRecord.Movement_Code__c:testRecord.Event_Code__c ;
            
            System.debug('@eventAndMovementCode'+eventAndMovementCode);                  
            
            
            System.debug('@testRecord.Event_DateTime_Text__c'+JSON.serialize(testRecord.Event_DateTime_Text__c));
            System.debug('@testRecord.Movement_Code__c'+JSON.serialize(testRecord.Movement_Code__c));
            System.debug('@testRecord.id'+testRecord.Id);
            
            ACFS_EventCode_FieldMapping__mdt eventCodeMapping =(matchOnEventAndMovementCode)? mapEventCodeContainerLocation.get(eventAndMovementCode): mapEventCodeFields.get(eventAndMovementCode);
            
            if(eventCodeMapping!=null){
                
                System.debug('@eventCodeMapping'+JSON.serialize(eventCodeMapping));
                System.debug('@eventCodeMapping.DateTime_Field_API_Name__c'+JSON.serialize(eventCodeMapping.DateTime_Field_API_Name__c));
                System.debug('@eventCodeMapping.Movement_Code__c'+JSON.serialize(eventCodeMapping.Movement_Field_API_Name__c));
                
                if(containerSummary!=null){
                    String containerSumaryDateValue =  (String)containerSummary.get(eventCodeMapping.DateTime_Field_API_Name__c);
                    System.debug('@containerSumaryDateValue'+JSON.serialize(containerSumaryDateValue));
                    String containerSumaryMovementCode = (matchOnEventAndMovementCode)? (String)containerSummary.get(eventCodeMapping.Movement_Field_API_Name__c):'';
                    System.debug('@containerSumaryMovementCode'+JSON.serialize(containerSumaryMovementCode));
                    
                    containerSumaryDateValue = String.isBlank(containerSumaryDateValue)?'':containerSumaryDateValue;
                     containerSumaryMovementCode = String.isBlank(containerSumaryMovementCode)?'':containerSumaryMovementCode;

                    boolean datefieldMatch = containerSumaryDateValue.equalsIgnoreCase(testRecord.Event_DateTime_Text__c);
                    boolean movementCodeMatch = (matchOnEventAndMovementCode)? containerSumaryMovementCode.equalsIgnoreCase(testRecord.Movement_Code__c):true;
                    
                    
                    System.debug('@datefieldMatch'+JSON.serialize(datefieldMatch));
                    System.debug('@movementCodeMatch'+JSON.serialize(movementCodeMatch));
                    System.debug('@containerSumaryDateValue'+JSON.serialize(containerSumaryDateValue));
                    System.debug('@containerSumaryMovementCode'+JSON.serialize(containerSumaryMovementCode));                   
                    
                    
                    
                    
                    
                    if(dateFieldMatch && movementCodeMatch){
                        testRecord.Status__c = 'Completed-Pass';
                        listOfTestDataToUpdate.add(testRecord);
                    }else{
                        String errorDetails = '';
                        if(!datefieldMatch) errorDetails = 'Date Mismatch\n';
                        if(!movementCodeMatch) errorDetails += 'Movement Code Mismatch\n';  
                        testRecord.Result_Details__c = errorDetails;
                        testRecord.Status__c = 'Completed-Fail';
                        listOfTestDataToUpdate.add(testRecord);
                    }                    
                    
                    
                    
                }// end of - if(eventCodeMapping!=null){
                
            }//end of (containerSummary!=null){
            
            
        } 
        
        return listOfTestDataToUpdate;
    }
    
    
    
    public static void prepareIdList(List<TEST_DATA_Platform_Event_Order_Container__c> scope){
        mapOfTestRecords = new Map<Id, TEST_DATA_Platform_Event_Order_Container__c>(scope); 
        // get all event codes, container number from platform event
        for(Id key : mapOfTestRecords.keySet()){
            
            if(mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP ||
               mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS){
                   allEventCodes.add(mapOfTestRecords.get(key).Event_Code__c );
               }
            if(mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP &&
               String.isNotBlank(mapOfTestRecords.get(key).Comtrac_Ref_Id__c)){
                   comtracRefIds.add(mapOfTestRecords.get(key).Comtrac_Ref_Id__c);
               }
            if(mapOfTestRecords.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS &&
               String.isNotBlank(mapOfTestRecords.get(key).Container_Key__c)){
                   containerKeys.add(mapOfTestRecords.get(key).Container_Key__c);      
               }
        }
        
        
    }
    
    
    public static void prepareEventCodeMapping(){
        Map<String, ACFS_EventCode_FieldMapping__mdt> eventFieldMappings = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
        Map<String, ACFS_EventCode_FieldMapping__mdt> containerLocationMappings = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
        // get map<EventCode,Custom Metadata object>   
        for(ACFS_EventCode_FieldMapping__mdt eventRec :[SELECT Id,DeveloperName,DateTime_Field_API_Name__c, Event_Code__c, 
                                                        Event_Description__c, Movement_Field_API_Name__c, 
                                                        Active__c, Source__c, Job_Type__c, Movement_Code__c, 
                                                        Movement_Code_Description__c, Current_Location__c, 
                                                        Container_Status__c, Key_Container_Events__c, 
                                                        Truck_ETA_Calc_Reference__c, Event_Code_Field_API_Name__c
                                                        FROM ACFS_EventCode_FieldMapping__mdt where Active__c = true
                                                        and Event_Code__c IN :allEventCodes])
        {
            eventFieldMappings.put(eventRec.Event_Code__c , eventRec); 
            containerLocationMappings.put(eventRec.Event_Code__c + eventRec.Movement_Code__c , eventRec);  			
        }        
        mapEventCodeFields = eventFieldMappings;
        mapEventCodeContainerLocation = containerLocationMappings;
        System.debug('@mapEventCodeFields'+mapEventCodeFields);
        System.debug('@mapEventCodeContainerLocation'+mapEventCodeContainerLocation);
    }  
    
    public static Map<String, ACFS_Container_Event_Summary__c> getContainerSummaryMapping(){
        Map<String, ACFS_Container_Event_Summary__c> containerEventRecs = new Map<String, ACFS_Container_Event_Summary__c>();
        
        String query = '';        
        query += ' SELECT '+ACFS_Utilities.getAllFields('ACFS_Container_Event_Summary__c');
        query += ' FROM ACFS_Container_Event_Summary__c ';
        
        //get map<ComtracRef Id,Container event summary object> for 1Stop
        if(comtracRefIds.size() > 0){
            String queryBycomtrac = '';
            queryBycomtrac = query + ' WHERE Comtrac_Ref_Id__c IN : comtracRefIds ';
            List<ACFS_Container_Event_Summary__c> CESByComtracId = database.query(queryBycomtrac);
            If(CESByComtracId.size()>0){
                for(ACFS_Container_Event_Summary__c summaryRec : CESByComtracId ){
                    containerEventRecs.put(summaryRec.Comtrac_Ref_Id__c, summaryRec);
                }
            }
            
        }
        
        // get map<ContainerKey ,Container Number,Container event summary object> for Maximas        
        if(containerKeys.size() > 0){
            String queryBycontainerKey = '';
            queryBycontainerKey = query + ' WHERE Container_Key__c IN :containerKeys ';
            List<ACFS_Container_Event_Summary__c> CESByContainerNo = database.query(queryBycontainerKey);
            If(CESByContainerNo.size()>0){
                for(ACFS_Container_Event_Summary__c summaryRec : CESByContainerNo ){
                    containerEventRecs.put(summaryRec.Container_Key__c, summaryRec);
                }
            }      
        }     
        System.debug('---->ContainerEventRecs :' + containerEventRecs);
        return containerEventRecs;
    }
    
    
    //finish
    global void finish(Database.BatchableContext BC){
        System.debug('@finished' + JSON.serialize(missingFields));
    }
}