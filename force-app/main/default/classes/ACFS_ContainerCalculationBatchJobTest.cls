@isTest
public class ACFS_ContainerCalculationBatchJobTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);

        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);

        //Create Yard
        List<ACFS_Address__c> yardaddresses =  ACFS_TestService.createACFSAddresses(1, 'NSW');
        
        ACFS_Address__c ydAddress = yardaddresses.get(0);
        ydAddress.Location__Latitude__s = -33.78782;
        ydAddress.Location__Longitude__s = 145.1915439;
        Database.update(ydAddress);

        List<ACFS_Location__c> currentYards= ACFS_TestService.createACFSLocations(yardaddresses,1,testAccs.get(0).Id);
        ACFS_Location__c currentYard = currentYards[0];
        currentYard.Location_Type__c = 'Yard';
        Database.update(currentYard);

       List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);

       ACFS_Container__c container = testContainers[0];

       container.ACFS_Current_Yard__c = currentYards[0].Id;
       container.Type_Size__c = '20GP';
       container.Billing_Party__c = testAccs[0].Id;
       update container;

       ACFS_Container__c container1 = testContainers[1];

       container1.Yard__c = currentYards[0].Id;
       container1.Type_Size__c = '40GP';
       container1.Billing_Party__c = testAccs[0].Id;
       update container1;

    }

    @isTest static void executeBatchJobTest() {
        Test.startTest();  
            System.debug('Test Start');
            //Database.executeBatch(new ACFS_YardContainerTotalBatchJob(),50);
            //Database.executeBatch(new ACFS_CustomerContainerTotalBatchJob(),50);
            ACFS_AccountContainerCalculatorScheduler.run(true);  
            ACFS_YardContainerCalculatorScheduler.run(true);  
        Test.stopTest();
    }
}