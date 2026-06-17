/**
 * @description       : Test class for ACFS_ContainerExceptionController
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-09-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-09-2020   TQDev   Initial Version
**/
@IsTest
public class ACFS_ContainerExceptionControllerTest {
	@testsetup
    public static void createtestData(){
         List<Account> testAccs = ACFS_TestService.createAccounts(1);
         List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
		 List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);                   
    }
    
    public static testmethod void getContainerRecordTest(){
    	Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        ACFS_Container__c conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c FROM ACFS_Container__c
                                           WHERE Customer__c = :accRec.Id LIMIT 1];
        ACFS_Container__c resultconRecs = ACFS_ContainerExceptionController.getContainerRecord(conRecs.Id);
		System.assertEquals(conRecs.Id, resultconRecs.Id);
    }
    
}