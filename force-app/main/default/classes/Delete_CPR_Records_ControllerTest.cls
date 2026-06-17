@isTest 
public class Delete_CPR_Records_ControllerTest {
    
  static testMethod void testMethod1(){
         List <CPR_Staging__c> lstIntError = new List<CPR_Staging__c>();
         
         CPR_Staging__c testError0 = new CPR_Staging__c();
         testError0.Article__c='Payload_ID_291096' ;
         lstIntError.add(testError0);
         CPR_Staging__c testError1 = new CPR_Staging__c();
         testError1.Article__c='Payload_ID_291099' ;
         lstIntError.add(testError1);
        
         insert  lstIntError;
         
         List <CPR_Staging__c> newErrorList = [Select Id,Name from CPR_Staging__c];
         Test.startTest();
         Test.setCurrentPage(Page.Custom_CPR_Delete);
         ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(newErrorList);
         stdSetController.setSelected(newErrorList);
         Delete_CPR_Records_Controller ext = new Delete_CPR_Records_Controller(stdSetController);
         ext.delete_now();   
             
         Test.stopTest();
     }
    
  static testMethod void testMethod2(){   
      
         List <CPR_Staging__c> newErrorList = [Select Id,Name from CPR_Staging__c];
         Test.startTest();
         Test.setCurrentPage(Page.Custom_IPE_Delete);
         ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(newErrorList);
         stdSetController.setSelected(newErrorList);
         Delete_CPR_Records_Controller ext = new Delete_CPR_Records_Controller(stdSetController);
         Test.stopTest();
     }

}