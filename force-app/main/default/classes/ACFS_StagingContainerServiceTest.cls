/**
 * @description       : Test class for ACFS_StagingContainerService 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 11-30-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev                             Initial Version
**/
@IsTest
public class ACFS_StagingContainerServiceTest {
    @testsetup
    public static void createtestData(){
         ACFS_TestService.createStagingOrders(1);
    }
    
    
    public static testmethod void verifyComtracGeneration(){
        
        List<Staging_Order__c> orderRecs = [SELECT Id FROM Staging_Order__c WHERE Customer_Order_Reference__c LIKE 'stagingOrderRef%'];
        
        Test.startTest();
        ACFS_TestService.createStagingContainers(orderRecs , 1);
        Staging_Container__c stagingcontainerRec = [SELECT Id, Container_No__c,Comtrac_Ref_Id__c FROM Staging_Container__c
                                          WHERE Staging_Order__c = :orderRecs[0].Id LIMIT 1];
        System.assertNotEquals(stagingcontainerRec.Comtrac_Ref_Id__c, null); 
        Test.stopTest();
         
    }
    
    
    public static testmethod void verifyCESRecordLink(){
        List<Staging_Order__c> orderRecs = [SELECT Id FROM Staging_Order__c WHERE Customer_Order_Reference__c LIKE 'stagingOrderRef%'];
		ACFS_TestService.createStagingContainers(orderRecs , 1);
        Staging_Container__c stagingcontainerRec = [SELECT Id, Container_No__c,Comtrac_Ref_Id__c FROM Staging_Container__c
                                          WHERE Staging_Order__c = :orderRecs[0].Id LIMIT 1];
        
        Set<id> containerIds = new Set<Id>();
        containerIds.add(stagingcontainerRec.Id);
        
        Test.startTest();
        ACFS_StagingContainerService.createCESRecordForStagingCon(containerIds);   
        Test.stopTest(); 
        Staging_Container__c updatedContainerRec = [SELECT Id, Name, Comtrac_Ref_Id__c, Container_Event_Summary__c 
          											  FROM Staging_Container__c
                                                      WHERE Staging_Order__c = :orderRecs[0].Id LIMIT 1];
        System.assertNotEquals(updatedContainerRec.Container_Event_Summary__c, null);
    }
    
    public static testmethod void deleteStagingcontainerRecord(){
        List<Staging_Order__c> orderRecs = [SELECT Id FROM Staging_Order__c WHERE Customer_Order_Reference__c LIKE 'stagingOrderRef%'];
		ACFS_TestService.createStagingContainers(orderRecs , 1);

        Test.startTest();
        Staging_Container__c stagingcontainerRec = [SELECT Id, Container_No__c,Comtrac_Ref_Id__c FROM Staging_Container__c
                                          WHERE Staging_Order__c = :orderRecs[0].Id LIMIT 1];
        Delete stagingcontainerRec; 
        Test.stopTest();
    }
    
    
}