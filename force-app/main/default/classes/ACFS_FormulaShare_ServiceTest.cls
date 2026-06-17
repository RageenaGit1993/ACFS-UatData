/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-03-2021
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   12-01-2020   TQDev								   Initial Version
 * 2.0   12-21-2020	  TQDev								   Test method for update
**/

@IsTest public without sharing class ACFS_FormulaShare_ServiceTest {
    
    @testsetup
    public static void createtestData(){
        String cusRTid= [select Id from RecordType where (DeveloperName=:ACFS_Constants.CUSTOMERRECORDTYPE) and (SobjectType=:ACFS_Constants.SACCOUNT)].Id;
        String ffTYid= [select Id from RecordType where (DeveloperName=:ACFS_Constants.FFRECORDTYPE) and (SobjectType=:ACFS_Constants.SACCOUNT)].Id;
        Profile cp = [select id from Profile where name=:ACFS_Constants.CUSPROFILE ];
        Profile fp = [select id from Profile where name=:ACFS_Constants.FFPROFILE ];

        User uo=ACFS_TestService.createPortalAccountOwner();
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = :ACFS_Constants.ADMINPS];
        insert new PermissionSetAssignment(AssigneeId = uo.id, PermissionSetId = ps.Id);
        System.runAs(uo) {

       
        Account accRecord=new Account();
        accRecord.Name='Test customer';
        accRecord.RecordTypeId = cusRTid;
        accRecord.OwnerID=uo.ID;
        insert accRecord;

        
         // Add a Contact to the account
        Contact mycontact = new Contact(FirstName='Test',LastName='User',Email='TestUser@email.com',AccountId=accRecord.id,OwnerId=uo.ID);
        insert mycontact;
     
        Account accRecord2=new Account();
        accRecord2.Name='Test freightforwarder';
        accRecord2.RecordTypeId = ffTYid;
        accRecord2.Third_Party_Community_Role__c='Test Role';
        accRecord2.OwnerID=uo.ID;
        insert accRecord2;
        
        Contact mycontact2 = new Contact(FirstName='Test2',LastName='User',Email='TestUser2@email.com',AccountId=accRecord2.id,OwnerID=uo.ID);
        insert mycontact2;
        
        //Create a User Record off of Contact (trying Portal method)        
        User u = new User();
        u.Username = mycontact.email;
		u.lastName='Test';
		u.Alias='Ter1';
		u.ProfileId=cp.id;
		u.CommunityNickname='testu';
        u.Email = mycontact.email;
        u.contactid = mycontact.id;
		u.languagelocalekey='en_US';
		u.localesidkey='en_US';
		u.timezonesidkey='America/Los_Angeles';
		u.emailencodingkey='UTF-8';
		insert u;  
        
        string accountid = accRecord.id;
        string password = null;
        
        string userid = site.createportaluser(u, accountid, password);
        system.debug(userid);
                
        //Create a User Record off of Contact (trying Portal method)        
        User u2 = new User();
        u2.Username = mycontact2.email;
		u2.lastName='Test2';
		u2.Alias='Ter2';
		u2.ProfileId=fp.id;
		u2.CommunityNickname='testu2';
        u2.Email = mycontact.email;
        u2.contactid = mycontact2.id;
		u2.languagelocalekey='en_US';
		u2.localesidkey='en_US';
		u2.timezonesidkey='America/Los_Angeles';
		u2.emailencodingkey='UTF-8';
		insert u2;  
        
        string account2id = accRecord2.id;
        string password2 = null;
        
        string user2id = site.createportaluser(u2, account2id, password2);
        system.debug(user2id);
    }
                
    }
    
     @IsTest public static void formulaShare_ServiceCreateTest() {
        Account cusAccount = [SELECT Id FROM Account WHERE Name = 'Test customer' LIMIT 1];
        Account ffAccount  = [SELECT Id FROM Account WHERE Name = 'Test freightforwarder' LIMIT 1];
        User uo=[select id from User where Email='portal.owner@test.com'];
                 System.runAs(uo) {
        AccountRelationship ar = new AccountRelationship();
        ar.AccountFromID = ffAccount.ID;
        ar.AccountToID = cusAccount.ID;
        ar.Name = 'Test a Relationship';
        ar.Type = 'Agency';
        insert ar;
        System.assert(ar.Id != null);
     }
     }
    
     @IsTest public static void  formulaShare_ServiceUpdateTest() {
        Account cusAccount = [SELECT Id FROM Account WHERE Name = 'Test customer' LIMIT 1];
        Account ffAccount  = [SELECT Id FROM Account WHERE Name = 'Test freightforwarder' LIMIT 1];
       User uo=[select id from User where Email='portal.owner@test.com'];
         System.runAs(uo) { 
        AccountRelationship ar = new AccountRelationship();
        ar.AccountFromID = ffAccount.ID;
        ar.AccountToID = cusAccount.ID;
        ar.Name = 'Test a Relationship';
        ar.Type = 'Agency';
        insert ar;
        
        ar.Name = 'Test Relationship update';
        update ar;
         
        System.assertEquals('Test Relationship update', ar.Name);
     }
     }
    
    @IsTest public static void  formulaShare_ServiceDeleteTest() {
        Account cusAccount = [SELECT Id FROM Account WHERE Name = 'Test customer' LIMIT 1];
        Account ffAccount  = [SELECT Id FROM Account WHERE Name = 'Test freightforwarder' LIMIT 1];
        User uo=[select id from User where Email='portal.owner@test.com'];
         System.runAs(uo) { 
        AccountRelationship ar = new AccountRelationship();
        ar.AccountFromID = ffAccount.ID;
        ar.AccountToID = cusAccount.ID;
        ar.Name = 'Test a Relationship';
        ar.Type = 'Agency';
        insert ar;
        
        Delete ar;
     }
    }

}