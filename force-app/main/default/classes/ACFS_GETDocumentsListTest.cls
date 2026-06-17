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
private class ACFS_GETDocumentsListTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);                   
    }
    
    @isTest static void getDocumentListTest() {
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            ACFS_GETDocumentsList.Requests request = new ACFS_GETDocumentsList.Requests();           
            request.containerId = containers.get(0).Id;
            List<ACFS_GETDocumentsList.Requests> requestList = new List<ACFS_GETDocumentsList.Requests>();
            requestList.add(request);
            
            List <ACFS_GETDocumentsList.Results> results = ACFS_GETDocumentsList.getDocumentList(requestList);
            if(!results.isEmpty()){
                ACFS_GETDocumentsList.Results result = results.get(0);
                System.assert(!result.documentList.isEmpty());             
            }
            
        }
        
        
    }
    
    @isTest static void updateContainersTest() {
        
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            ACFS_UpdateContainerDocumentType.Requests request = new ACFS_UpdateContainerDocumentType.Requests(); 
            String containerId =  containers.get(0).Id;
            request.containerId = containerId;
            request.fieldAPI = 'Documents_AQIS_Release__c';
            request.applicableTo = ACFS_UpdateContainerDocumentType.APPLICABLE_TO_CONTAINER;
            List<ACFS_UpdateContainerDocumentType.Requests> requestList = new List<ACFS_UpdateContainerDocumentType.Requests>();
            requestList.add(request);
            
            List <ACFS_UpdateContainerDocumentType.Results> results = ACFS_UpdateContainerDocumentType.updateContainers(requestList);
            if(!results.isEmpty()){
                ACFS_UpdateContainerDocumentType.Results result = results.get(0);
                System.assert(result.isSuccess);             
                
                String soql  = 'SELECT Id ,'+ request.fieldAPI+' FROM ACFS_Container__c where id=:containerId';
                System.debug('@ query' + soql);
                
                //Get Container to copy from
                List<ACFS_Container__c> containersFromList = Database.query(soql);
                
                //If List is not empty
                if(!containersFromList.isEmpty()){
                    sObject copyFromContainer = containersFromList.get(0);
                    boolean value = (boolean)copyFromContainer.get(request.fieldAPI);
                    System.debug('@Value'+ value);
                    System.assert(value);
                    
                }
                
                
                Test.startTest();
                
                
                ContentVersion contentVersion = new ContentVersion(
                    Title          = 'a picture',
                    PathOnClient   = 'Pic.jpg',
                    VersionData    = Blob.valueOf('Test Content'),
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
                
                ACFS_GetUploadedDocumentsList.Request requestListDocument = new ACFS_GetUploadedDocumentsList.Request();             
                requestListDocument.containerId = containerId;
                
                List<ACFS_GetUploadedDocumentsList.Request> requestListDocuments = new List<ACFS_GetUploadedDocumentsList.Request>();
                requestListDocuments.add(requestListDocument);
                
                List <ACFS_GetUploadedDocumentsList.Result> resultsDocuments = ACFS_GetUploadedDocumentsList.getUploadedDocumentList(requestListDocuments);
                
            }
            
        }
    }
    
    @isTest static void updateOrderTest() {
        
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id,Order__c from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            ACFS_UpdateContainerDocumentType.Requests request = new ACFS_UpdateContainerDocumentType.Requests(); 
            String containerId =  containers.get(0).Id;
            request.containerId = containerId;
            request.fieldAPI = 'Documents_AQIS_Release__c';
            request.applicableTo = ACFS_UpdateContainerDocumentType.APPLICABLE_TO_ORDER;
            request.orderId = containers.get(0).Order__c;
            List<ACFS_UpdateContainerDocumentType.Requests> requestList = new List<ACFS_UpdateContainerDocumentType.Requests>();
            requestList.add(request);
            
            List <ACFS_UpdateContainerDocumentType.Results> results = ACFS_UpdateContainerDocumentType.updateContainers(requestList);
            
            
                            Test.startTest();
                
                
                ContentVersion contentVersion = new ContentVersion(
                    Title          = 'b picture',
                    PathOnClient   = 'Picb.jpg',
                    VersionData    = Blob.valueOf('Test Contentb'),
                    IsMajorVersion = true);
                
                contentVersion.Document_Type__c = 'AQIS ORDER(Release)';
                insert contentVersion;
                List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
                
                if(!documents.isEmpty()){
                    ContentDocumentLink cdl = new ContentDocumentLink();
                    cdl.LinkedEntityId = containers.get(0).Order__c;
                    cdl.ContentDocumentId = documents[0].Id;
                    cdl.ShareType = 'V';
                    cdl.Visibility = 'AllUsers';
                    insert cdl;                   
                }
                
                
                Test.stopTest();
                
                ACFS_GetUploadedDocumentsListOrder.Request requestListDocument = new ACFS_GetUploadedDocumentsListOrder.Request();             
                requestListDocument.orderId = containers.get(0).Order__c;
                
                List<ACFS_GetUploadedDocumentsListOrder.Request> requestListDocuments = new List<ACFS_GetUploadedDocumentsListOrder.Request>();
                requestListDocuments.add(requestListDocument);
                
                List <ACFS_GetUploadedDocumentsListOrder.Result> resultsDocuments = ACFS_GetUploadedDocumentsListOrder.getUploadedDocumentList(requestListDocuments);
            
        }
    }
    
    @isTest static void updateContainersErrorTest() {
        List<Order> orders = [select id from Order limit 1];
        List<ACFS_Container__c> containers= [select id from ACFS_Container__c where Order__c=:orders];
        
        if(!orders.isEmpty() && !containers.isEmpty()){
            
            ACFS_UpdateContainerDocumentType.Requests request = new ACFS_UpdateContainerDocumentType.Requests(); 
            String containerId =  containers.get(0).Id;
            request.containerId = containerId;
            request.fieldAPI = null;
            request.applicableTo = ACFS_UpdateContainerDocumentType.APPLICABLE_TO_ORDER;
            List<ACFS_UpdateContainerDocumentType.Requests> requestList = new List<ACFS_UpdateContainerDocumentType.Requests>();
            requestList.add(request);
            
            List <ACFS_UpdateContainerDocumentType.Results> results = ACFS_UpdateContainerDocumentType.updateContainers(requestList);
            if(!results.isEmpty()){
                ACFS_UpdateContainerDocumentType.Results result = results.get(0);
                System.debug('Result'+JSON.serialize(result));
                System.assert(!result.isSuccess);
            }
        }
    }
}