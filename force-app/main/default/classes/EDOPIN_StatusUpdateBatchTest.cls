@isTest
public class EDOPIN_StatusUpdateBatchTest {
    
     @testSetup static void setup() {
         
        list<ACFS_EDO__c> edoContainerTest =new list<ACFS_EDO__c>();
        ACFS_EDO__c edoTest = new ACFS_EDO__c();
        edoContainerTest.add(edoTest);
        insert edoContainerTest;   
         
        list<ACFS_EDO_Container__c> edoContainer =new list<ACFS_EDO_Container__c>();
        ACFS_EDO_Container__c edo = new ACFS_EDO_Container__c();
        edo.ACFS_EDO__c = edoContainerTest[0].Id;
        edo.EDO_PIN_Validation_Status__c ='To Be Reviewed';
        edoContainer.add(edo);
        insert edoContainer;
    }

    @isTest static void check(){
        Test.startTest();
            EDOPIN_StatusUpdateBatch edoBatch = new EDOPIN_StatusUpdateBatch();
            database.executeBatch(edoBatch);
        Test.stopTest();
        
    }
}