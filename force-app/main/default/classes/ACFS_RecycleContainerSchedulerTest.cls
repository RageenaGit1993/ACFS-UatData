@IsTest
public class ACFS_RecycleContainerSchedulerTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);  

        for(ACFS_Container__c container:testContainers ){
            container.Integration_Sender__c = 'BUNNINGS';
        }
        
        System.debug(Database.update(testContainers, false));
        
    }
    @isTest 
    static void ACFS_RecycleContainerSchedulerTest() {

        System.debug('MT Park '+Date.today().addDays(-8));
        ACFS_Container_Event_Summary__c testCES = new ACFS_Container_Event_Summary__c();
        testCES.Container_At_MT_Park__c = Date.today().addDays(-8);

        insert testCES;

        ACFS_Container__c updatedContainerRec = [SELECT Id FROM ACFS_Container__c LIMIT 1];

        ACFS_Container__c con = new ACFS_Container__c();
        con.Id = updatedContainerRec.Id;
        con.Container_Event_Summary__c = testCES.Id;
        update con;

        Test.startTest();
        ACFS_RecycleContainerScheduler.run(true);  
        Test.stopTest();
    }
}