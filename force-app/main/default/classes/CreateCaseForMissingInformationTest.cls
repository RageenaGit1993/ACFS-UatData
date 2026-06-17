/**
* @description       : Test class for ScheduleCreateCaseForMissingInformation
* @author            : TQDev
* @group             : 
* @last modified on  : 
* @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
* Modifications Log 
* Ver   Date         Author   Modification
* 1.0   28-05-2021   TQDev   Initial Version
**/
@IsTest
public class CreateCaseForMissingInformationTest {
    @testsetup
    public static void createtestData(){
        List<Account> testAccs = ACFS_TestService.createAccounts(1);
        List<Order> testOrders = ACFS_TestService.createOrders(testAccs,1);
        List<ACFS_Container__c> testContainers = ACFS_TestService.createContainers(testOrders,1);        
    }
    
    public static testmethod void testCreateCaseForMissingInformation(){
         List<ACFS_Container__c> testContainers = [SELECT Id, Vessel_Schedule__c  
                                                   FROM ACFS_Container__c];    
         
         ACFS_Container__c container = testContainers.get(0);

             
         Vessel_Schedule__c vs = new Vessel_Schedule__c();
         vs.ETA__c = System.now() + 1;
         insert  vs;
		 
         container.Vessel_Schedule__c = vs.id;
         container.Customs_Status__c = 'CONDCLEAR';
         container.Documents_AQIS_Direction__c = false;
         container.Documents_AQIS_Release__c = false;
         container.Cargo_Type__c = 'HAZ';
         container.Documents_HAZ__c = false;
         update container;
        
         testContainers = [SELECT Id, Vessel_Schedule__c, Timeline__c   
                                                   FROM ACFS_Container__c];  
        System.debug('testContainers'+testContainers);
        
        // Seconds Minutes Hours Day_of_month Month Day_of_week optional_year
        String CRON_EXP =  '0 0 23 * * ?';
         
        Test.startTest();

        //   String jobId = System.schedule('ScheduleCreateCaseForMissingInformation',
         //   CRON_EXP,
          //  new ScheduleCreateCaseForMissingInformation());
         
        Test.stopTest();
	}
}