@isTest 
public class Delete_IPE_Records_ControllerTest {
    
  static testMethod void testMethod1(){
         List <Integration_Paperless_Error__c> lstIntError = new List<Integration_Paperless_Error__c>();
         
         Integration_Paperless_Error__c testError0 = new Integration_Paperless_Error__c();
         testError0.Payload_ID__c='Payload_ID_291096' ;
         lstIntError.add(testError0);
         Integration_Paperless_Error__c testError1 = new Integration_Paperless_Error__c();
         testError1.Payload_ID__c='Payload_ID_291099' ;
         lstIntError.add(testError1);
        
         insert  lstIntError;
         
         List <Integration_Paperless_Error__c> newErrorList = [Select Id,Name from Integration_Paperless_Error__c];
         Test.startTest();
         Test.setCurrentPage(Page.Custom_IPE_Delete);
         ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(newErrorList);
         stdSetController.setSelected(newErrorList);
         Delete_IPE_Records_Controller ext = new Delete_IPE_Records_Controller(stdSetController);
         ext.delete_now();   
             
         Test.stopTest();
     }
    
  static testMethod void testMethod2(){   
      
         List <Integration_Paperless_Error__c> newErrorList = [Select Id,Name from Integration_Paperless_Error__c];
         Test.startTest();
         Test.setCurrentPage(Page.Custom_IPE_Delete);
         ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(newErrorList);
         stdSetController.setSelected(newErrorList);
         Delete_IPE_Records_Controller ext = new Delete_IPE_Records_Controller(stdSetController);
         Test.stopTest();
     }

}