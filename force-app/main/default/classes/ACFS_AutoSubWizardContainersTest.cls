/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_AutoSubWizardContainersTest
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   31-01-2022   TQDev   							Initial Version

**/
@IsTest
public class ACFS_AutoSubWizardContainersTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);  
		
        for(ACFS_Container__c container:testContainers ){
            container.CC_Auto_Submit_Override__c = true;
            container.Integration_Sender__c = 'WIZARD';
        }
        
        System.debug(Database.update(testContainers, false));
        
    }
    @isTest 
    static void ACFS_ContainerAutoSubmissionSchedulerTest() {
        Test.startTest();
        ACFS_AutoSubWizardContainersScheduler.run(true);  
        Test.stopTest();
    }
}