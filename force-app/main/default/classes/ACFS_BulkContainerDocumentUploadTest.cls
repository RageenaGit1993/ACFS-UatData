@IsTest
public class ACFS_BulkContainerDocumentUploadTest {

    @testsetup
    public static void createtestData(){
         List<Account> testAccs = ACFS_TestService.createAccounts(1);
         List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
         List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders, 2);
         
    }

    static testmethod void getContainerDataTest(){
        Test.startTest();
        ACFS_Container__c container = [Select Id , Name from ACFS_Container__c limit 1];
        ACFS_BulkContainerDocumentUpload.getContainerData( 'Name', container.Name);
        Test.stopTest();
    }

    static testmethod void updateContainers(){
        Test.startTest();
        List<ACFS_Container__c> container = [Select Id , Name from ACFS_Container__c limit 2];
        //ACFS_BulkContainerDocumentUpload.getContainerData( 'Name', container.Name);

        ContentVersion contentVersion = new ContentVersion(
                    Title          = 'a picture',
                    PathOnClient   = 'Pic.jpg',
                    VersionData    = Blob.valueOf('Test Content'),
                    IsMajorVersion = true);
        insert contentVersion;

        ContentVersion contentVersion1 = new ContentVersion(
                    Title          = 'a picture',
                    PathOnClient   = 'Pic.jpg',
                    VersionData    = Blob.valueOf('Test Content1'),
                    IsMajorVersion = true);
        insert contentVersion1;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

         //create ContentDocumentLink  record
         ContentDocumentLink cdl = new ContentDocumentLink();
         cdl.LinkedEntityId = container[0].Id;
         cdl.ContentDocumentId = documents[0].Id;
         cdl.ShareType = 'V';
         cdl.Visibility = 'AllUsers';
         insert cdl;

         ContentDocumentLink cdl1 = new ContentDocumentLink();
         cdl1.LinkedEntityId = container[0].Id;
         cdl1.ContentDocumentId = documents[1].Id;
         cdl1.ShareType = 'V';
         cdl1.Visibility = 'InternalUsers';
         insert cdl1;

        List<ACFS_BulkContainerDocumentUpload.Requests> reqList = new List<ACFS_BulkContainerDocumentUpload.Requests>();
        ACFS_BulkContainerDocumentUpload.Requests req = new ACFS_BulkContainerDocumentUpload.Requests();
        req.fieldAPI = 'Documents_AQIS_Direction__c';
        req.containerId = Id.valueOf(container[0].Id);
        req.contentDocumentIds = new List<String>{Id.valueOf(documents[0].Id),Id.valueOf(documents[1].Id)};
        req.documentCode = '';
        req.remarks = 'Test Remark';
        req.selectedContainerIds = Id.valueOf(container[1].Id);

        reqList.add(req);

        ACFS_BulkContainerDocumentUpload.updateContainers(reqList);

        Test.stopTest();
    }
}