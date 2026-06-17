@isTest
public class ACFS_WharfExceptionNotificationBatchTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);

        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> containerRecs = ACFS_TestService.createContainers(testOrders,1);

         // Add a Contact to the account
         Contact mycontact = new Contact(FirstName='Test',LastName='User',Email='TestUser@email.com',AccountId=testAccs[0].id);
         insert mycontact;

        ACFS_Container__c container = new ACFS_Container__c();
        container.id = containerRecs[0].Id;
        container.Shipment_Type__c = 'Full Container';
        container.Port_Time_Slot_TO_Date__c = Date.newInstance(2023, 05, 11);
        update container;

        //ACFS_Address__c port =  ACFS_TestService.createPort('AUFRE');

        /*EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'Wharf Exception Notification';
        validEmailTemplate.DeveloperName = 'Wharf_Exception_Notification';
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.FolderId = UserInfo.getUserId();

        insert validEmailTemplate;*/

        Notification__c note = new Notification__c();
        note.Notification_Type__c = 'Wharf Exception Notification';
        note.Email_Group_Type__c = 'Customers';
        note.Email_Template_Name__c = 'Wharf Exception Notification';
        note.Active__c = true;
        insert note;

        Email_Group__c emailGrp = new Email_Group__c();
        emailGrp.Name = 'Test Acc-Customers';
        emailGrp.Email_Group_Type__c = 'Customers';
        emailGrp.description__c = 'Test Acc-Customers';
        insert emailGrp;

        Account_Email_Group__c aeg = new Account_Email_Group__c();
        aeg.Consignee__c = testAccs[0].Id;
        aeg.Email_Group__c = emailGrp.Id;
        insert aeg;

        Contact_Email_Group__c ceg = new Contact_Email_Group__c();
        ceg.Contact__c = mycontact.Id;
        ceg.Email_Group__c = emailGrp.Id;
        insert ceg;

    }

    @isTest static void executeBatchJobTest() {
        Test.startTest();  
            //System.debug('Test Start');
            //Database.executeBatch(new ACFS_WharfExceptionNotificationBatch(),50);
            
            ACFS_NotificationScheduler.run(true);  
        
        Test.stopTest();
    }
}