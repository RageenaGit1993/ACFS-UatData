global class ACFS_TestPlatformEventBatchJob implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.stateful{
    
    public String whereClause = '';
    
    
    public ACFS_TestPlatformEventBatchJob(){      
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
        
        //prepare platform event
        List<ACFS_Order_ContainerEvent__e> platformEvents = preparePlatformEvents(scope);
          System.debug('platformEvents'+JSON.serialize(platformEvents));
        //fire platform event
        if(!platformEvents.isEmpty()){
               List<Database.SaveResult> saveResults = EventBus.publish(platformEvents);
	 		   System.debug('saveResult'+saveResults);
        }
    
        
         
    }
    
    public static List<ACFS_Order_ContainerEvent__e> preparePlatformEvents(List<TEST_DATA_Platform_Event_Order_Container__c> scope){
       List<ACFS_Order_ContainerEvent__e> platformEvents = new List<ACFS_Order_ContainerEvent__e>();
       
        for(TEST_DATA_Platform_Event_Order_Container__c testdata:scope ) {
            ACFS_Order_ContainerEvent__e event = new ACFS_Order_ContainerEvent__e();
                event.Comtrac_Ref_Id__c         = testdata.Comtrac_Ref_Id__c ;
                event.Consignee_Code__c         = testdata.Consignee_Code__c;
                event.Container_Key__c          = testdata.Container_Key__c;
                event.Container_Number__c       = testdata.Container_Number__c;
                event.Customer_Code__c          = testdata.Customer_Code__c;
                event.DischargePort__c          = testdata.DischargePort__c;
                event.Event_Code__c             = testdata.Event_Code__c;
                event.Event_DateTime__c         = testdata.Event_DateTime__c;
                event.Event_Date_Time_Text__c   = testdata.Event_DateTime_Text__c;
                event.Event_Source__c           = testdata.Event_Source__c;
                event.Event_Source_Id__c        = testdata.Event_Source_Id__c;
                event.Extra__c                  = testdata.Extra__c;
                event.Lloyds_Number__c          = testdata.Lloyds_Number__c;
                event.LoadingPort__c            = testdata.LoadingPort__c;
                event.Movement_Code__c          = testdata.Movement_Code__c;
                event.Order_Number__c           = testdata.Order_Number__c;
                event.Port_Reference_Number__c  = testdata.Port_Reference_Number__c;
                event.Port_TimeSlot_From__c     = testdata.Port_TimeSlot_From__c;
                event.Port_TimeSlot_From_Text__c= testdata.Port_TimeSlot_From_Text__c;
                event.Port_TimeSlot_To__c       = testdata.Port_TimeSlot_To__c;
                event.Port_TimeSlot_To_Text__c  = testdata.Port_TimeSlot_To_Text__c;
                event.TruckID__c                = testdata.TruckID__c;
                event.Vessel_Name__c            = testdata.Vessel_Name__c;
                event.Voyage_Number__c          = testdata.Voyage_Number__c;
            
            platformEvents.add(event);
        }
        
        return platformEvents;
    }
    //finish
    global void finish(Database.BatchableContext BC){
    }
}