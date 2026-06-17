/**
 * @description       : Testclass for ACFS_PreorderService
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 11-30-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev                             Initial Version
**/
@IsTest
public class ACFS_PreorderServiceTest {
    
    public static testmethod void verifyComtracGeneration(){
        Test.startTest();        
        ACFS_TestService.createPreOrders(10);
        Test.stopTest();        
        Preorder__c preorderRec = [SELECT Id,Comtrac_Ref_Id__c FROM Preorder__c
                                   WHERE Customer_Name__c LIKE 'preOrderAcc%' LIMIT 1];
        System.assertNotEquals(preorderRec.Comtrac_Ref_Id__c, null);         
    }
    
    public static testmethod void verifyCESRecordLink(){        
        Test.startTest();
        ACFS_TestService.createPreOrders(10);
        Test.stopTest();       
        Preorder__c preorderRec = [SELECT Id,Comtrac_Ref_Id__c,Container_Event_Summary__c FROM Preorder__c
                                   WHERE Customer_Name__c LIKE 'preOrderAcc%' LIMIT 1];
        System.assertNotEquals(preorderRec.Container_Event_Summary__c, null);       
    }
    
    public static testmethod void deletePreorderRecord(){
        ACFS_TestService.createPreOrders(1);        
        Test.startTest();
        Preorder__c preorderRec = [SELECT Id,Comtrac_Ref_Id__c,Container_Event_Summary__c FROM Preorder__c
                                   WHERE Customer_Name__c LIKE 'preOrderAcc%' LIMIT 1];
        Delete preorderRec;
        Test.stopTest();
    }
}