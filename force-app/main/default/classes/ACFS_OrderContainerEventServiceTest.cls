/**
* @description       : Test class for ACFS_OrderContainerEventService
* @author            : TQDev
* @group             : 
* @last modified on  : 03-01-2021
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
* Modifications Log 
* Ver   Date         Author   Modification
* 1.0   27-11-2020   TQDev   Initial Version
**/
@IsTest
public class ACFS_OrderContainerEventServiceTest {
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(2);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,5);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,5);        
        ACFS_TestService.createPreOrders(5);      

        List<Staging_Order__c> testStagingOrderRecs = ACFS_TestService.createStagingOrders(5);
        ACFS_TestService.createStagingContainers(testStagingOrderRecs , 5);
        
        Profile adminprofile = [SELECT id, Name FROM Profile where name = 'System Administrator' ].get(0);  
        User adminuser = new User(firstname= 'testces',
                                  lastname='admin',
                                  Alias='testad',
                                  email = 'testcesadmin@test.com',
                                  username= 'testcesadmin@test.com', 
                                  profileId= adminprofile.id, 
                                  emailencodingkey='UTF-8',
                                  languagelocalekey='en_US',
                                  localesidkey='en_US',
                                  timezonesidkey='America/Los_Angeles');
        insert adminuser;
        
        
    }
    
    public static testmethod void publishBulkContainerEvent(){
        User admUser = [SELECT Id FROM User WHERE email = 'testcesadmin@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = admUser.id, PermissionSetId = ps.Id);
        System.runAs(admUser) {
            Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
            ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping('ARRIVED_WHARF');
            ACFS_Container_Location_CMT__mdt conLocationRec = ACFS_MetadataService.getMovementCodeMapping('ARRIVED_WHARF_WF_YD'); 
            If(eventMetaRec != null){
                List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
                String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
                List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                   Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                   WHERE Customer__c = :accRec.Id];
                If(conRecs.size() > 0){
                    ACFS_TestService.updateContainerKey(conRecs);
                    List<ACFS_Container__c> updatedconRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                              Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                              WHERE Customer__c = :accRec.Id];
                    for(ACFS_Container__c conRec : updatedconRecs)
                    {
                        ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                        newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_MAXIMAS ;
                        newPEvent.Order_Number__c = conRec.Order__r.Customer_Ref__c;
                        newPEvent.Customer_Code__c = conRec.Customer__r.CC_Customer_Code__c;
                        newPEvent.Container_Number__c = conRec.Name;
                        newPEvent.Container_Key__c = conRec.CC_Container_Key__c;
                        newPEvent.Movement_Code__c = (conLocationRec != null) ? conLocationRec.Movement_Code__c : '';
                        newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                        newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                        newPEvent.Job_Type__c = 'Import';
                        newPEvent.Branch_Code__c = 'SY';
                        
                        eventList.add(newPEvent);                                  
                    }
                    
                    Test.startTest();
                    EventBus.publish(eventList);        
                    Test.stopTest();
                    ACFS_Container_Event_Summary__c cesRec = getCESRec(updatedconRecs[0].CC_Container_Key__c, fieldAPI, ACFS_Constants.EVENTSOURCE_MAXIMAS , ''  );
                    ///System.assertNotEquals(cesRec.get(fieldAPI), null);
                }            
            }
        }
    }
    
    
    public static testmethod void publishPairedBulkContainerEvent(){
        User admUser = [SELECT Id FROM User WHERE email = 'testcesadmin@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = admUser.id, PermissionSetId = ps.Id);
        System.runAs(admUser) {
            Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
            ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping('DEPART_WHARF');
            ACFS_Container_Location_CMT__mdt conLocationRec = ACFS_MetadataService.getMovementCodeMapping('DEPART_WHARF_WF_YD'); 
            
            ACFS_EventCode_FieldMapping__mdt paireventMetaRec = ACFS_MetadataService.getEventCodeMapping('ARRIVED_WHARF');
            ACFS_Container_Location_CMT__mdt pairconLocationRec = ACFS_MetadataService.getMovementCodeMapping('ARRIVED_WHARF_WF_YD'); 
            
            If(eventMetaRec != null){
                List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
                String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
                List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                   Comtrac_Ref_Id__c,Container_Event_Summary__c  FROM ACFS_Container__c
                                                   WHERE Customer__c = :accRec.Id];
                List<ACFS_Container_Event_Summary__c> cesRecs = new List<ACFS_Container_Event_Summary__c>();
                List<Id> cesIds = new List<Id>();
                If(conRecs.size() > 0){
                    ACFS_TestService.updateContainerKey(conRecs);
                    List<ACFS_Container__c> updatedconRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                              Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                              WHERE Customer__c = :accRec.Id];
                    for(ACFS_Container__c conRec : updatedconRecs)
                    {
                        ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                        newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_MAXIMAS ;
                        newPEvent.Order_Number__c = conRec.Order__r.Customer_Ref__c;
                        newPEvent.Customer_Code__c = conRec.Customer__r.CC_Customer_Code__c;
                        newPEvent.Container_Number__c = conRec.Name;
                        newPEvent.Container_Key__c = conRec.CC_Container_Key__c;
                        newPEvent.Movement_Code__c = (conLocationRec != null) ? conLocationRec.Movement_Code__c : '';
                        newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                        newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                        
                        cesIds.add(conRec.Container_Event_Summary__c);                    
                        eventList.add(newPEvent); 
                        
                    }
                    for(ACFS_Container_Event_Summary__c ces : [SELECT Id FROM ACFS_Container_Event_Summary__c
                                                               WHERE Id IN : cesIds]){
                                                                   ces.put(paireventMetaRec.DateTime_Field_API_Name__c , String.ValueOf(System.now()));
                                                                   ces.put(paireventMetaRec.Movement_Field_API_Name__c , conLocationRec.Movement_Code__c);
                                                                   cesRecs.add(ces);
                                                               }
                    update cesRecs;
                    
                    Test.startTest();
                    EventBus.publish(eventList);        
                    Test.stopTest();
                    
                    ACFS_Container_Event_Summary__c cesRec = getCESRec(updatedconRecs[0].CC_Container_Key__c, fieldAPI,ACFS_Constants.EVENTSOURCE_MAXIMAS , ''  );
                   // System.assertEquals(conLocationRec.Container_Location__c , cesRec.Container_Location__c );
                }            
            } 
        }
    }
    
    public static testmethod void publishBulkPortEvent(){
        User admUser = [SELECT Id FROM User WHERE email = 'testcesadmin@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = admUser.id, PermissionSetId = ps.Id);
        System.runAs(admUser) {
            Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
            ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping('WHARF_TIME_SLOT_BOOKING');
            ACFS_Container_Location_CMT__mdt conLocationRec = ACFS_MetadataService.getMovementCodeMapping('WHARF_TIME_SLOT_BOOKING'); 
            
            If(eventMetaRec != null){
                List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
                String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
                List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                   Comtrac_Ref_Id__c FROM ACFS_Container__c
                                                   WHERE Customer__c = :accRec.Id];
                If(conRecs.size() > 0){
                    ACFS_TestService.updateContainerKey(conRecs);
                    List<ACFS_Container__c> updatedconRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                              Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                              WHERE Customer__c = :accRec.Id];
                    for(ACFS_Container__c conRec : updatedconRecs)
                    {
                        ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                        newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_MAXIMAS ;
                        newPEvent.Order_Number__c = conRec.Order__r.Customer_Ref__c;
                        newPEvent.Customer_Code__c = conRec.Customer__r.CC_Customer_Code__c;
                        newPEvent.Container_Number__c = conRec.Name;
                        newPEvent.Container_Key__c = conRec.CC_Container_Key__c;
                        newPEvent.Movement_Code__c = (conLocationRec != null) ? conLocationRec.Movement_Code__c : '';
                        newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                        newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_TimeSlot_From_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_TimeSlot_To_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_Reference_Number__c = 'PortRef';
                        
                        eventList.add(newPEvent);                                  
                        
                    }
                    Test.startTest();
                    EventBus.publish(eventList);        
                    Test.stopTest();
                    
                    ACFS_Container_Event_Summary__c cesRec = getCESRec(updatedconRecs[0].CC_Container_Key__c, fieldAPI ,ACFS_Constants.EVENTSOURCE_MAXIMAS , '' );
                   // System.assertNotEquals(String.valueOf(cesRec.Port_TimeSlot_From_Text__c), null);
                    
                }            
            }
        }
    }
    
    public static testmethod void publishCARSTEvent(){
        User admUser = [SELECT Id FROM User WHERE email = 'testcesadmin@test.com' LIMIT 1];
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = admUser.id, PermissionSetId = ps.Id);
        System.runAs(admUser) {
            Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
            ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping(ACFS_Constants.EVENTCODEDEV_CARST);
            
            If(eventMetaRec != null){
                List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
                String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
                List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                                   Comtrac_Ref_Id__c FROM ACFS_Container__c
                                                   WHERE Customer__c = :accRec.Id];
                If(conRecs.size() > 0){
                    ACFS_TestService.updateContainerKey(conRecs);
                    List<ACFS_Container__c> updatedconRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                              Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                              WHERE Customer__c = :accRec.Id];
                    for(ACFS_Container__c conRec : updatedconRecs)
                    {
                        ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                        newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_1STOP ;
                        newPEvent.Order_Number__c = conRec.Order__r.Customer_Ref__c;
                        newPEvent.Customer_Code__c = conRec.Customer__r.CC_Customer_Code__c;
                        newPEvent.Container_Number__c = conRec.Name;
                        newPEvent.Comtrac_Ref_Id__c = conRec.Comtrac_Ref_Id__c;
                        newPEvent.Movement_Code__c = '';
                        newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                        newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_TimeSlot_From_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_TimeSlot_To_Text__c = String.ValueOf(System.now());
                        newPEvent.Port_Reference_Number__c = 'PortRef';
                        newPEvent.CARST__c = 'CLEAR';
                        
                        eventList.add(newPEvent);                                  
                        
                    }
                    Test.startTest();
                    EventBus.publish(eventList);        
                    Test.stopTest();
                    
                    ACFS_Container_Event_Summary__c cesRec = getCESRec(updatedconRecs[0].CC_Container_Key__c, fieldAPI ,ACFS_Constants.EVENTSOURCE_1STOP ,conRecs[0].Comtrac_Ref_Id__c  );
                    //System.assertEquals(cesRec.get('Latest_Customs_Status__c'), 'CLEAR');
                    
                }            
            }
        }
    }
    
    public static testmethod void publishImportPreadviceEvent(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping(ACFS_Constants.EVENTCODEDEV_IMPORTPREADVICE);
        
        If(eventMetaRec != null){
            List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
            String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
            List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                               Comtrac_Ref_Id__c FROM ACFS_Container__c
                                               WHERE Customer__c = :accRec.Id];
            If(conRecs.size() > 0){
                for(ACFS_Container__c conRec : conRecs)
                {
                    ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                    newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_1STOP ;
                    newPEvent.Order_Number__c = conRec.Order__r.Customer_Ref__c;
                    newPEvent.Customer_Code__c = conRec.Customer__r.CC_Customer_Code__c;
                    newPEvent.Container_Number__c = conRec.Name;
                    newPEvent.Comtrac_Ref_Id__c = conRec.Comtrac_Ref_Id__c;
                    newPEvent.Movement_Code__c = '';
                    newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                    newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                    newPEvent.Vessel_Name__c = 'Travel Ship';
                    newPEvent.Voyage_Number__c = 'FC031A1';
                    newPEvent.Lloyds_Number__c = '92387411';
                    
                    eventList.add(newPEvent);                                  
                    
                }
                Test.startTest();
                EventBus.publish(eventList);        
                Test.stopTest();
                
                
                ACFS_Container__c conRec = [SELECT Id , X1Stop_VesselName__c, X1Stop_VesselId__c, X1Stop_VoyageNo__c
                                            FROM ACFS_Container__c
                                            WHERE Name = :conRecs[0].Name LIMIT 1];
                
                //System.assertEquals(conRec.X1Stop_VesselName__c, 'Travel Ship');
                
            }            
        }
        
    }
    
    public static testmethod void publishPreOrderEvent(){
        ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping(ACFS_Constants.EVENTCODEDEV_IMPORTPREADVICE);
        
        If(eventMetaRec != null){
            List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
            String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
            LIST<Preorder__c> preorderRecs = [SELECT Id, Customer_Name__c, Container_Number__c,Customer_Order_Reference__c,
                                              Comtrac_Ref_Id__c FROM Preorder__c
                                              WHERE Customer_Name__c LIKE 'preOrderAcc%'];
            If(preorderRecs.size() > 0){
                for(Preorder__c preRec : preorderRecs)
                {
                    ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                    newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_1STOP ;
                    newPEvent.Order_Number__c = preRec.Customer_Order_Reference__c;
                    newPEvent.Customer_Code__c = preRec.Customer_Name__c;
                    newPEvent.Container_Number__c = preRec.Container_Number__c;
                    newPEvent.Comtrac_Ref_Id__c = preRec.Comtrac_Ref_Id__c;
                    newPEvent.Movement_Code__c = '';
                    newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                    newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                    newPEvent.Vessel_Name__c = 'Travel Ship';
                    newPEvent.Voyage_Number__c = 'FC031A1';
                    newPEvent.Lloyds_Number__c = '92387411';
                    newPEvent.DischargePort__c = 'AUFRE';
                    
                    eventList.add(newPEvent);                                  
                    
                }
                Test.startTest();
                EventBus.publish(eventList);        
                Test.stopTest();
                
                
                Preorder__c orderRec = [SELECT Id , Container_Number__c, X1Stop_VesselName__c, X1Stop_VesselId__c, X1Stop_VoyageNo__c
                                        FROM Preorder__c
                                        WHERE Container_Number__c = :preorderRecs[0].Container_Number__c LIMIT 1];
                
                //System.assertEquals(orderRec.X1Stop_VesselName__c, 'Travel Ship');
                
            }            
        }
        
    }
    
    private static testmethod void publishStagingContainerEventCode(){
        ACFS_EventCode_FieldMapping__mdt eventMetaRec = ACFS_MetadataService.getEventCodeMapping(ACFS_Constants.EVENTCODEDEV_IMPORTPREADVICE);
        
        If(eventMetaRec != null){
            List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
            String fieldAPI = eventMetaRec.DateTime_Field_API_Name__c;
            List<Staging_Container__c> containerRecs = [SELECT Id, Staging_Order__r.Customer_Order_Reference__c,
                                                        Comtrac_Ref_Id__c, Container_No__c FROM Staging_Container__c
                                                        WHERE Staging_Order__r.Customer_Order_Reference__c LIKE 'stagingOrderRef%'];
            
            If(containerRecs.size() > 0){
                for(Staging_Container__c stgConRec : containerRecs)
                {
                    ACFS_Order_ContainerEvent__e newPEvent = new ACFS_Order_ContainerEvent__e();
                    newPEvent.Event_Source__c = ACFS_Constants.EVENTSOURCE_1STOP ;
                    newPEvent.Container_Number__c = stgConRec.Container_No__c;
                    newPEvent.Comtrac_Ref_Id__c = stgConRec.Comtrac_Ref_Id__c;
                    newPEvent.Movement_Code__c = '';
                    newPEvent.Event_Code__c = eventMetaRec.Event_Code__c;
                    newPEvent.Event_Date_Time_Text__c = String.ValueOf(System.now());
                    newPEvent.Vessel_Name__c = 'Travel Ship';
                    newPEvent.Voyage_Number__c = 'FC031A1';
                    newPEvent.Lloyds_Number__c = '92387411';
                    newPEvent.DischargePort__c = 'AUFRE';
                    
                    eventList.add(newPEvent);                                  
                    
                }
                Test.startTest();
                EventBus.publish(eventList);        
                Test.stopTest();
                
                
                Staging_Container__c conRec = [SELECT Id , X1Stop_VesselName__c, X1Stop_VesselId__c, X1Stop_VoyageNo__c
                                               FROM Staging_Container__c
                                               WHERE Container_No__c = :containerRecs[0].Container_No__c LIMIT 1];
                
               // System.assertEquals(conRec.X1Stop_VesselName__c, 'Travel Ship');
            }
        }
    }
    
    public static testmethod void publishUnAvailableEventCode(){
        Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        
        List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                           Comtrac_Ref_Id__c FROM ACFS_Container__c
                                           WHERE Customer__c = :accRec.Id LIMIT 1];
        List<ACFS_Order_ContainerEvent__e> eventList = new List<ACFS_Order_ContainerEvent__e>();
        
        ACFS_Order_ContainerEvent__e newPEvent1 = new ACFS_Order_ContainerEvent__e();
        newPEvent1.Event_Source__c = ACFS_Constants.EVENTSOURCE_MAXIMAS ;
        newPEvent1.Order_Number__c = conRecs[0].Order__r.Customer_Ref__c;
        newPEvent1.Customer_Code__c = conRecs[0].Customer__r.CC_Customer_Code__c;
        newPEvent1.Container_Number__c = conRecs[0].Name;
        newPEvent1.Container_Key__c = conRecs[0].CC_Container_Key__c;
        newPEvent1.Movement_Code__c = '';
        newPEvent1.Event_Code__c = 'NOTAVAILABLE';
        newPEvent1.Event_Date_Time_Text__c = String.ValueOf(System.now());
        
        eventList.add(newPEvent1);
        
        Test.startTest();
        EventBus.publish(eventList);        
        Test.stopTest();
        
        List<Exception_Log__c> exepRecs = [SELECT Id, Exception_Description__c ,Class_Name__c
                                           FROM Exception_Log__c
                                           WHERE Class_Name__c = :ACFS_Constants.CLASSNAME_CES_ERROR];
        System.assert((exepRecs.size()>0));
        
    }
    
    public static ACFS_Container_Event_Summary__c getCESRec (String conKey, String fieldAPI, String eventSource, String comtracId ){
        String queryString = 'SELECT Id, Container_Location__c , Port_TimeSlot_From_Text__c,Latest_Customs_Status__c,Container_Number__c,' ;
        queryString        =  queryString + fieldAPI;
        queryString 	   =  queryString + ' FROM ACFS_Container_Event_Summary__c';
        if(eventSource == ACFS_Constants.EVENTSOURCE_MAXIMAS){
            //queryString        =  queryString + ' WHERE Container_Number__c= :conNo AND CC_Customer_Code__c =:customerCode AND Order_Ref_Number__c =:orderNo LIMIT 1';   
            queryString        =  queryString + ' WHERE Container_Key__c = :conKey LIMIT 1';   
        }
        else if(eventSource == ACFS_Constants.EVENTSOURCE_1STOP){
            queryString        =  queryString + ' WHERE Comtrac_Ref_Id__c = :comtracId LIMIT 1';
        }
        System.debug('-----> QueryString:' + queryString);
        ACFS_Container_Event_Summary__c querycesRec = Database.query(queryString);
        System.debug('----->QueryRec:' + querycesRec);
        System.debug('-----> Container Number:' + querycesRec.Container_Number__c);
        System.debug('-----> Container Location:' + querycesRec.Container_Location__c);
        System.debug('-----> Latest Customs Status:' + querycesRec.Latest_Customs_Status__c);
        System.debug('-----> FieldAPI Value:' + querycesRec.get(fieldAPI));
        return querycesRec;
    }
    
    
    
}