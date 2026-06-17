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
public class ACFS_ServiceRequestTriggerHandlerTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,2);                   
    }
    
    @isTest 
    static void CreateupdateServiceRequestTest() {
        
        
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            
            ACFS_Service_Request__c sreq = new ACFS_Service_Request__c();
            sreq.Container__c = containers[0].Id;
            sreq.Service_Request_Date_Text__c = '2022-01-22T00:00:00';
            
            Test.startTest();
            insert sreq;
            update sreq;
            Test.stopTest();
        }
    }
}