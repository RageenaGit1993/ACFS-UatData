@isTest
public class ACFS_CalculateDehireDaysBatchTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);

        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,1);

        //Create Address 
        List<ACFS_Address__c> addresses =  ACFS_TestService.createACFSAddresses(1, 'WA');

        ACFS_Address__c port = new ACFS_Address__c();
        port.id = addresses[0].Id;
        port.ACFS_Primary_Type__c = 'Port';
        update port;

        ACFS_Container__c container = new ACFS_Container__c();
        container.id = containerRecs[0].Id;
        container.Port__c = port.Id;
        container.Collection_Request_Received__c = datetime.newInstance(2023, 05, 24, 12, 30, 0);
        update container;

    }

    @isTest static void executeBatchJobTest() {
        Test.startTest();  
            System.debug('Test Start');
            //Database.executeBatch(new ACFS_CalculateDehireDaysBatch(),50);
            ACFS_CalculateDehireDaysBatchScheduler.run(true);  
        Test.stopTest();
    }
}