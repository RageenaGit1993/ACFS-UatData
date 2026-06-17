/**
* @description       : Test class for ACFS_GETDocumentsListTest
* @author            : TQDev
* @group             : 
* @last modified on  : 12-09-2020
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author   Modification
* 1.0   12-09-2020   TQDev   Initial Version
**/

@IsTest
private class ACFS_ContentManagerServiceTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);                   
    }
    
    
    @isTest static void fetchContentDocumentsTest() {
        
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            String containerId =  containers.get(0).Id;
            
            
            Test.startTest();
            
            
            ContentVersion contentVersion = new ContentVersion(
                Title          = 'c picture',
                PathOnClient   = 'Picc.jpg',
                VersionData    = Blob.valueOf('Test Content c'),
                IsMajorVersion = true);
            
            contentVersion.Document_Type__c = 'AQIS ORDER(Release)';
            insert contentVersion;
            List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
            
            if(!documents.isEmpty()){
                ContentDocumentLink cdl = new ContentDocumentLink();
                cdl.LinkedEntityId = containerId;
                cdl.ContentDocumentId = documents[0].Id;
                cdl.ShareType = 'V';
                cdl.Visibility = 'AllUsers';
                insert cdl;                   
            }
            
            
            Test.stopTest();
      ACFS_ContentManagerService.fetchContentDocuments(containerId, true) ;    
           
        }
        
    }
}