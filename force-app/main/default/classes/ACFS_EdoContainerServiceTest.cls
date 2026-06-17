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
public class ACFS_EdoContainerServiceTest {
    @testsetup
    public static void createtestData(){
        List<Account> testAccs 				   	= ACFS_TestService.createAccounts(1);
        List<Order> testOrders 					= ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers 	= ACFS_TestService.createContainers(testOrders,5);
        List<ACFS_EDO__c> testEDOOrders 		= ACFS_TestService.createEDOOrders(1);        
    }
    
    public static testmethod void linkEDOWithContainerTest(){        
        List<Order> testOrders = [SELECT Id, Account.Name FROM Order WHERE Account.Name LIKE 'Test Acc%'];
        List<ACFS_Container__c> containerRecs = [SELECT Id, Name, CC_Status__c FROM ACFS_Container__c
                                                 WHERE Order__c = :testOrders[0].Id];
        List<ACFS_EDO__c> edoRec = [SELECT Id FROM ACFS_EDO__c WHERE Email_Date_Time_Received__c =: System.Today() LIMIT 1];
        List<ACFS_EDO_Container__c> edoContainerRecs = new List<ACFS_EDO_Container__c>();
        
        ACFS_Container__c container = containerRecs[0];
        container.CC_Status__c = 'Open';
        update container;
        
        for(ACFS_Container__c conRec : containerRecs){
            ACFS_EDO_Container__c edoConRec = new ACFS_EDO_Container__c();
            edoConRec.ACFS_EDO__c = edoRec[0].Id;
            edoConRec.Container_Number__c = conRec.Name;
            edoConRec.PIN__c = conRec.Name;
            edoContainerRecs.add(edoConRec);
        }
        
        Test.startTest();
        insert edoContainerRecs;    
        Test.stopTest();
        
        ACFS_Container__c linkedContainerRec = [SELECT EDO_for_Container__c FROM ACFS_Container__c WHERE Id =: containerRecs[0].Id];
        System.assertEquals(edoContainerRecs[0].Id, linkedContainerRec.EDO_for_Container__c);
        
    }
    
    public static testmethod void containerNoneIdentifiedTest(){        
        List<Order> testOrders = [SELECT Id, Account.Name FROM Order WHERE Account.Name LIKE 'Test Acc%'];
        List<ACFS_Container__c> containerRecs = [SELECT Id, Name FROM ACFS_Container__c
                                                 WHERE Order__c = :testOrders[0].Id];
        List<ACFS_EDO__c> edoRec = [SELECT Id FROM ACFS_EDO__c WHERE Email_Date_Time_Received__c =: System.Today() LIMIT 1];
        List<ACFS_EDO_Container__c> edoContainerRecs = new List<ACFS_EDO_Container__c>();
        
        for(ACFS_Container__c conRec : containerRecs){
            ACFS_EDO_Container__c edoConRec = new ACFS_EDO_Container__c();
            edoConRec.ACFS_EDO__c = edoRec[0].Id;
            edoConRec.Container_Number__c = conRec.Name + 'none';
            edoConRec.PIN__c = conRec.Name + 'none';
            edoContainerRecs.add(edoConRec);
        }
        
        Test.startTest();
        insert edoContainerRecs;    
        Test.stopTest();
        
        ACFS_EDO_Container__c linkedEdoConRec = [SELECT Id, Container_Link_Status__c FROM ACFS_EDO_Container__c WHERE Id =:edoContainerRecs[0].Id];        
        System.assertEquals(ACFS_Constants.PICKLIST_VALUE_EDOCONTAINER_NONE, linkedEdoConRec.Container_Link_Status__c);
        
    }
    
    public static testmethod void updateOldEdoContainerTest(){        
        List<Order> testOrders = [SELECT Id, Account.Name FROM Order WHERE Account.Name LIKE 'Test Acc%'];
        ACFS_Container__c containerRec = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,
                                          Comtrac_Ref_Id__c FROM ACFS_Container__c
                                          WHERE Order__c = :testOrders[0].Id LIMIT 1];
        ACFS_EDO__c edoRec = [SELECT Id FROM ACFS_EDO__c WHERE Email_Date_Time_Received__c =: System.Today() LIMIT 1];
        
        ACFS_EDO_Container__c oldEdoConRec = new ACFS_EDO_Container__c();
        oldEdoConRec.ACFS_EDO__c = edoRec.Id;
        oldEdoConRec.Container_Number__c = containerRec.Name;
        oldEdoConRec.PIN__c = 'old pin';
        insert oldEdoConRec;
        
        Test.startTest();
        ACFS_EDO_Container__c edoConRec = new ACFS_EDO_Container__c();
        edoConRec.ACFS_EDO__c = edoRec.Id;
        edoConRec.Container_Number__c = containerRec.Name;
        edoConRec.PIN__c = containerRec.Name;
        insert edoConRec;    
        Test.stopTest();
        
        ACFS_EDO_Container__c oldLinkedEdoConRec = [SELECT Id, Is_Latest__c, PIN__c FROM ACFS_EDO_Container__c WHERE Id =:oldEdoConRec.Id];        
        System.assertEquals(False, oldLinkedEdoConRec.Is_Latest__c);        
    }  
    
    public static testmethod void deleteEDOContainerRecord(){
        List<Order> testOrders = [SELECT Id, Account.Name FROM Order WHERE Account.Name LIKE 'Test Acc%'];
        List<ACFS_Container__c> containerRecs = [SELECT Id, Name FROM ACFS_Container__c
                                                 WHERE Order__c = :testOrders[0].Id];
        List<ACFS_EDO__c> edoRec = [SELECT Id FROM ACFS_EDO__c WHERE Email_Date_Time_Received__c =: System.Today() LIMIT 1];
        List<ACFS_EDO_Container__c> edoContainerRecs = new List<ACFS_EDO_Container__c>();
        
        for(ACFS_Container__c conRec : containerRecs){
            ACFS_EDO_Container__c edoConRec = new ACFS_EDO_Container__c();
            edoConRec.ACFS_EDO__c = edoRec[0].Id;
            edoConRec.Container_Number__c = conRec.Name;
            edoConRec.PIN__c = conRec.Name;
            edoContainerRecs.add(edoConRec);
        }
        insert edoContainerRecs;
        
        delete edoContainerRecs[0];
    }
    
    public static testmethod void testEDOTrigger(){
        //This is to cover edo delete scenario        
        List<ACFS_EDO__c> testDummyOrders = ACFS_TestService.createEDOOrders(1);  
        if(!testDummyOrders.isEmpty()){
            ACFS_EDO__c testEDO = testDummyOrders.get(0);
            testEDO.Timezone__c = 'Australia/Sydney';
            Database.update(testEDO, false);            
        }
         Database.delete(testDummyOrders, false);      
    }
    
    public static testmethod void testLinkEdoandContainerBatchJob(){
        Test.startTest();
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/service/linkedo?jobId'+UserInfo.getUserId(); 
        req.httpMethod = 'GET';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        RestContext.response = res;
        String jobId = ACFS_LinkEdoRestService.doGet();
        System.debug(jobId);
        Test.stopTest();   
    }
}