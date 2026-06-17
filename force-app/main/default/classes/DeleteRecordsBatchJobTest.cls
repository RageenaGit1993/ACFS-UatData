@isTest 
public class DeleteRecordsBatchJobTest {
    
    @testsetup
    public static void createtestData(){

        List <CPR_Staging__c> cprList = new List<CPR_Staging__c>();
        
        CPR_Staging__c crpRec01 = new CPR_Staging__c();
        crpRec01.Article__c='Payload_ID_291096' ;
        crpRec01.createddate=system.today()- 90;
        cprList.add(crpRec01);
        CPR_Staging__c crpRec02 = new CPR_Staging__c();
        crpRec02.Article__c='Payload_ID_291099' ;
        crpRec02.createddate=system.today()- 90;
        cprList.add(crpRec02);
       
        insert  cprList;

        List <Integration_Paperless_Error__c> lstIntError = new List<Integration_Paperless_Error__c>();
        
        Integration_Paperless_Error__c testError0 = new Integration_Paperless_Error__c();
        testError0.Payload_ID__c='Payload_ID_291096' ;
        testError0.createddate=system.today()- 90;
        lstIntError.add(testError0);
        Integration_Paperless_Error__c testError1 = new Integration_Paperless_Error__c();
        testError1.Payload_ID__c='Payload_ID_291099' ;
        testError1.createddate=system.today()- 90;
        lstIntError.add(testError1);
       
        insert  lstIntError;
    }

    @isTest static void testMethod1(){
        
        Test.startTest();
        CPRDeleteRecordsBatchJob CPRBatchJob = new CPRDeleteRecordsBatchJob();
        Database.executeBatch(CPRBatchJob);    
        Test.stopTest();
    }
}