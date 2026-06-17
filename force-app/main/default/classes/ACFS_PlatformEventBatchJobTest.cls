/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_PlatformEventBatchJobTest
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   31-01-2022   TQDev   							Initial Version

**/
@IsTest
public class ACFS_PlatformEventBatchJobTest {
    
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(2);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,5);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,5);  
		

        Profile adminprofile = [SELECT id, Name FROM Profile where name = 'System Administrator' ].get(0);  
        User adminuser = new User(firstname= 'testces',
                                  lastname='pe',
                                  Alias='testpe',
                                  email = 'testpeadmin@testbatchjob.com',
                                  username= 'testpeadmin@testbatchjob.com', 
                                  profileId= adminprofile.id, 
                                  emailencodingkey='UTF-8',
                                  languagelocalekey='en_US',
                                  localesidkey='en_US',
                                  timezonesidkey='America/Los_Angeles');
        insert adminuser;

        
    }
    
    @isTest 
    static void ACFS_TestPlatformEventBatchJobTest() {
         User adminuser = [SELECT Id FROM User WHERE email = 'testpeadmin@testbatchjob.com' LIMIT 1];
         PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = adminuser.id, PermissionSetId = ps.Id);
        List<TEST_DATA_Platform_Event_Order_Container__c> testRecords = new List<TEST_DATA_Platform_Event_Order_Container__c>();
        System.runAs(adminuser) {
            
            Account accRec = [SELECT Id FROM Account WHERE Name LIKE 'Test Acc%' LIMIT 1];
        
			
        
                List<ACFS_Container__c> conRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                   Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                   WHERE Customer__c = :accRec.Id];
                If(conRecs.size() > 0){
                    ACFS_TestService.updateContainerKey(conRecs);
                    List<ACFS_Container__c> updatedconRecs = [SELECT Id, Name, Order__r.Customer_Ref__c, Customer__r.CC_Customer_Code__c,CC_Container_Key__c,
                                                              Comtrac_Ref_Id__c, Container_Event_Summary__c FROM ACFS_Container__c
                                                              WHERE Customer__c = :accRec.Id];
                    for(ACFS_Container__c conRec : updatedconRecs)
                    {
                        TEST_DATA_Platform_Event_Order_Container__c testdata = new TEST_DATA_Platform_Event_Order_Container__c();
                          testdata.Comtrac_Ref_Id__c = conRec.Order__r.Customer_Ref__c; 
                          testdata.Consignee_Code__c=conRec.CC_Container_Key__c ;
                          testdata.Container_Key__c=conRec.CC_Container_Key__c;
                          testdata.Container_Number__c=conRec.Name;
                          testdata.Event_Code__c= 'HL034';
                          testdata.Event_DateTime_Text__c= '2022-03-09T15:00:88';
                          testdata.Event_Source__c=ACFS_Constants.EVENTSOURCE_MAXIMAS;
                          testdata.Movement_Code__c= 'SY-YD[F]-S';
                        
                        testRecords.add(testdata);                                  
                    }

                    if(!testRecords.isEmpty()){
                        Database.insert(testRecords, false);
                    }                    

		       } 
        }
        
        Test.startTest();
        Database.executeBatch(new ACFS_TestPlatformEventBatchJob()) ;
        Database.executeBatch(new ACFS_ReconcileTestPlatformEventBatchJob()) ;
        Test.stopTest();
        
    }
}