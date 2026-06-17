/**
* @description       : Test class for ACFS_EdoContainerService
* @author            : TQDev
* @group             : 
* @last modified on  : 01-02-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                            Modification
* 1.0   01-02-2021   TQDev                             Initial Version
**/
@IsTest
public class ACFS_ContainerAutoSubmissionTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);  
		
        for(ACFS_Container__c container:testContainers ){
            container.CC_Auto_Submit_Override__c = true;
        }
        
        System.debug(Database.update(testContainers, false));
        
    }
    @isTest 
    static void ACFS_ContainerAutoSubmissionSchedulerTest() {
        Test.startTest();
        	//ACFS_ContainerAutoSubmissionScheduler.run(true);  //Commented as it fails in production with the job already exists message.      	
            System.schedule('ACFS_ContainerAutoSubmissionSchedulerTest-00',  '0 00 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
            System.schedule('ACFS_ContainerAutoSubmissionSchedulerTest-30',  '0 30 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());                   
        Test.stopTest();
    }
}