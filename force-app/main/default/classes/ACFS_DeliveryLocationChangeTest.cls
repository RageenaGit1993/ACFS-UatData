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
public class ACFS_DeliveryLocationChangeTest {
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);  
        ACFS_TestService.createIntegrationCustomerLookup('QLD','BMART','BMART','9404');
        ACFS_Container__c container = testContainers.get(0);
        
    }
    
    @isTest static void deliveryLocationChangeTest() {
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        if(!orders.isEmpty() && !containers.isEmpty()){
            Test.startTest();
            ACFS_Container__c container = containers.get(0);  
            
            container.Integration_Primary_ID__c = 'BMART';
            container.Integration_Sender__c = 'BMART';
            container.Delivery_Location_Customer_Sup_Order__c = '9505';
            System.debug(Database.update(container, false));
            
            ACFS_Integration_Customer_Lookup__c icl = [select id,Integration_Sender__c,Integration_Customer_Code__c,Integration_Address_Code__c from ACFS_Integration_Customer_Lookup__c  ];
            System.debug('@ icl' + icl);
            container.Delivery_Location_Customer_Sup_Order__c = '9404';
            System.debug(Database.update(container, false));
            Test.stopTest();
            
        }
    }
        
        @isTest static void deliveryLocationErrorTest() {
            Test.startTest();
            String orderId = UserInfo.getUserId();
            String containerId = UserInfo.getUserId();
            ID jobID = System.enqueueJob(new ACFS_DeliveryLocationQueueable(orderId,containerId,null));
            Test.stopTest();
        }

}