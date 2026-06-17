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
class ACFS_UpdateContainersTest {
    
   	@testsetup
    public static void createtestData(){
         List<Account> testAccs = ACFS_TestService.createAccounts(1);
         List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
		 List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);                   
    }
    
    @isTest static void updateContainerTest() {

        
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
           
        if(!orders.isEmpty() && !containers.isEmpty()){
		
            UpdateContainersInvocable.Requests request = new UpdateContainersInvocable.Requests();
            request.orderId = orders.get(0).Id;
      		request.containerId = containers.get(0).Id;
			List<UpdateContainersInvocable.Requests> requestList = new List<UpdateContainersInvocable.Requests>();
            requestList.add(request);

            Test.startTest();
            	UpdateContainersInvocable.updateContainers(requestList);
            Test.stopTest();
        }
        
    	
	}

}