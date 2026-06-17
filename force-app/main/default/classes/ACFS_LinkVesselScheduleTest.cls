/**
* @description       : Test class for ACFS_GETDocumentsListTest
* @author            : TQDev
* @group             : 
* @last modified on  : 12-09-2020
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author   Modification
* 1.0   12-09-2020   TQDev   Initial Version
**/

@IsTest
private class  ACFS_LinkVesselScheduleTest {
    
       @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);

        String hack = '-';        

        //Create Master data for VS
        ACFS_Location_Master_Data__c masterData = new ACFS_Location_Master_Data__c();
        masterData.Port_Code__c = hack;
        masterData.Terminal_ID__c = 'DPWARE';
        masterData.Type__c = 'Wharf';
        masterData.ACFS_Code__c = 'DPWQLD';
        insert masterData;
        
        Vessel_Schedule__c vs = new Vessel_Schedule__c();       

        vs.UN_Loc_Code__c = hack;
        vs.Ship_Operator_Voyage_In__c = hack;
        vs.Lloyds_ID__c = hack;
        vs.Terminal_ID__c = 'DPWARE';

        
        vs.ETA_Date__c = System.today();
        insert vs;   
        
        System.debug('@VS created' + JSON.serialize(vs));
        
        ACFS_Location__c loc = new ACFS_Location__c();
        loc.X1Stop_Codes__c = 'DPWARE';
        loc.Name = 'DPWARE';
        loc.CC_External_Code__c = 'DPWQLD';
        loc.Location_Type__c ='Wharf';        
        insert loc;
        
        
        
       
            
    }
    
    @isTest static void executeBatchJobTest() {
        
                List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id,Vessel_Schedule_Identifier__c from ACFS_Container__c where Order__c=:orders];
        System.debug('@@@@container'+JSON.serialize(containers));
        if(!orders.isEmpty() && !containers.isEmpty()){
             List<String> ids = new List<String>();
            for(ACFS_Container__c container:containers ){
               ids.add(container.id);                
            }
            Test.startTest();
            Id batchJobId = ACFS_BatchApexController.executeBatchJob(String.join(ids, ','));
            ACFS_BatchApexController.getBatchJobStatus(batchJobId);
            Test.stopTest();
        }
        
    }
    
        @isTest static void executeBatchJobStatusTest() {
        
            Test.startTest();
            Id batchJobId = Database.executeBatch(new ACFS_LinkVesselScheduleBatchJob('Not Processed,None Identified',null));
            Test.stopTest();
        
    }

        @isTest static void executeBatchJobDeltaHoursTest() {
           
            Test.startTest();
            Id batchJobId = Database.executeBatch(new ACFS_LinkVesselScheduleBatchJob(true));
            Test.stopTest();

        
    }    
    
     @isTest static void containerLinkVesselScheduleControllerTest() {
    
                List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id,Vessel_Schedule_Identifier__c from ACFS_Container__c where Order__c=:orders];
        System.debug('@@@@container'+JSON.serialize(containers));
        if(!orders.isEmpty() && !containers.isEmpty()){
        
               PageReference pageRef = Page.ContainerLinkVesselSchedule;
         Test.setCurrentPage(pageRef);
		//pageRef.getParameters().put('Id', String.valueOf(container.Id));
         ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(containers);
            stdSetController.setSelected(containers);
        ContainerLinkVesselScheduleController testContainerPlan = new ContainerLinkVesselScheduleController(stdSetController);
            PageReference ref = testContainerPlan.redirectToLC();
        }
     
    }
    
    @isTest static void testScheduler() {        
         test.starttest();
         ACFS_LinkVesselScheduleScheduler linkSchedule = new ACFS_LinkVesselScheduleScheduler ();   
         String chron = '0 0 23 * * ?';        
         system.schedule('Test Sched', chron, linkSchedule);
         test.stopTest();
    }
    
    @isTest static void linkVSRestServiceTest() {
        
        Test.startTest();
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/service/linkvs?jobId'+UserInfo.getUserId(); 
        req.httpMethod = 'GET';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        RestContext.response = res;
        String jobId = ACFS_LinkVesselScheduleRestService.doGet();
        System.debug(jobId);
        Test.stopTest();         
        
    } 

}