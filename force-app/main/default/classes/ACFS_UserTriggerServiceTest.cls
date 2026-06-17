/**
 * @description       : Test class for ACFS_UserTriggerService
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 15-12-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   15-12-2020   TQDev   Initial Version
**/
@IsTest
public class ACFS_UserTriggerServiceTest {
	@testsetup
    public static void createtestData(){
    	User portalAccountOwner = ACFS_TestService.createPortalAccountOwner();  
		ACFS_TestService.createCommunityUser(portalAccountOwner);   
    }
    
    public static testmethod void updateUserProfile(){
        User testUser = [SELECT Id, ContactId, FirstName, LastName, Email 
                         FROM User
                         WHERE FirstName = 'CommunityUserFirst' LIMIT 1];
        system.runAs(testUser){
            Test.startTest();        
            testUser.FirstName = 'NameChange';
            update testUser;
            Test.stopTest();
        }
        Contact updatedContact = [SELECT Id, FirstName 
                                  FROM Contact
                                  WHERE Id = :testUser.ContactId LIMIT 1];
        
        System.assertEquals('NameChange', updatedContact.FirstName);
        
    }
}