/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_VesselScheduleVBSTest
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   02-02-2022   TQDev   							Initial Version

**/
@IsTest
public class ACFS_DeliveryCollectionTest {
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainersImport = ACFS_TestService.createContainers(testOrders,2);
        List<ACFS_Container__c> testContainersExport = ACFS_TestService.createContainers(testOrders,2);
        
                Vessel_Schedule__c vs = new Vessel_Schedule__c();
        String hack = '-';
        vs.UN_Loc_Code__c = hack;
        vs.Ship_Operator_Voyage_In__c = hack;
        vs.Lloyds_ID__c = hack;
        vs.Terminal_ID__c = 'DPWARE';
        vs.ETA__c = System.today().addDays(2);   
        insert vs;   

       
    }
    
    @isTest 
    static void getWhereClauseDeliveryTest(){
        ACFS_GetListOfContainers.Requests request = new ACFS_GetListOfContainers.Requests();
        request.requestedDate = System.today();
        request.deliveryStatus = 'Planning';
        request.deliveryLocation = UserInfo.getUserId();
        request.operation = 'Delivery';
         
        List<ACFS_GetListOfContainers.Requests> requests = new List<ACFS_GetListOfContainers.Requests>{request};
        ACFS_GetListOfContainers.getWhereClause(requests);
    }  

    @isTest 
    static void getWhereClauseCollectionTest(){
        ACFS_GetListOfContainers.Requests request = new ACFS_GetListOfContainers.Requests();
        request.collectionDate = System.today();
        request.collectionStatus = 'Planning';
        request.deliveryLocation = UserInfo.getUserId();
        request.operation = 'Collection';
         
        List<ACFS_GetListOfContainers.Requests> requests = new List<ACFS_GetListOfContainers.Requests>{request};
        ACFS_GetListOfContainers.getWhereClause(requests);
    }

    @isTest 
    static void getWhereClauseWarehouseTest(){
        ACFS_GetListOfContainers.Requests request = new ACFS_GetListOfContainers.Requests();
        request.requestedDate = System.today();
        request.warehouseStatus = 'Planning';
        request.warehouseLocation = UserInfo.getUserId();
        request.operation = 'Warehouse';
         
        List<ACFS_GetListOfContainers.Requests> requests = new List<ACFS_GetListOfContainers.Requests>{request};
        ACFS_GetListOfContainers.getWhereClause(requests);
    }
    
    @isTest 
    static void getRecordsDLTest() {
        
        List<Vessel_Schedule__c> vsList = [select id from Vessel_Schedule__c];
        
        if(!vsList.isEmpty()){
            Vessel_Schedule__c vs = vsList.get(0);
            Test.startTest();
            Integer total = ACFS_LightningDataTableController.getTotalCount('Vessel_Schedule__c','id  != null');
            System.debug('@Total'+ total);
            ACFS_LightningDataTableController.getRecords('ACFS_Container__c', 'VBS_Not_Booked',                                                             
                                                             null, null, 'id  != null');
            
   
            Test.stopTest();
        }
        
    }

          @isTest 
    static void requestForUnpackTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
            Test.startTest();
           ACFS_LightningDataTableController.requestForUnpack(containerList);
            Test.stopTest();
        }
        
    }
    
         @isTest 
    static void requestCollectionTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
            Test.startTest();
           ACFS_LightningDataTableController.requestCollection(containerList);
            Test.stopTest();
        }
        
    }
         @isTest 
    static void requestForDeliveryTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
            Test.startTest();
           ACFS_LightningDataTableController.requestForDelivery(containerList);
            Test.stopTest();
        }
        
    }
     @isTest 
    static void sendRecordsForPlanningTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
            Test.startTest();
           ACFS_LightningDataTableController.sendRecordsForPlanning(containerList);
            Test.stopTest();
        }
        
    }

    @isTest 
    static void requestCancellationTest() {
        
        List<ACFS_Container__c> containerList = [select id from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
     
            Test.startTest();
        	ACFS_LightningDataTableController.requestCancellation(containerList);
            Test.stopTest();
        }
        
    }    

     @isTest 
    static void saveContainerRecordsTest() {
        
        List<ACFS_Container__c> containerList = [select id,Job_Type__c from ACFS_Container__c];
        
        if(!containerList.isEmpty()){
     
            Test.startTest();
            String eventSrc = 'Collection';
        	ACFS_LightningDataTableController.saveContainerRecords(containerList, eventSrc);
            Test.stopTest();
        }
        
    } 
   
    
     @isTest 
    static void UpdateContainerToPlanningStateTest(){
        
        List<ACFS_Container__c> containerList = [select id,Name from ACFS_Container__c];
        
        ACFS_UpdateContainerToPlanningState.Request request = new ACFS_UpdateContainerToPlanningState.Request();
        if(!containerList.isEmpty()){
             request.csvString = containerList.get(0).Name;
        }
       
         
        List<ACFS_UpdateContainerToPlanningState.Request> requests = new List<ACFS_UpdateContainerToPlanningState.Request>{request};
        ACFS_UpdateContainerToPlanningState.execute(requests);
    }    
    
    

    
}