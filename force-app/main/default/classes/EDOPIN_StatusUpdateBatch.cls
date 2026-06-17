global class EDOPIN_StatusUpdateBatch implements Database.Batchable<sObject>{
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
       String query = 'SELECT Id,EDO_PIN_Validation_Status__c FROM ACFS_EDO_Container__c where EDO_PIN_Validation_Status__c In( \'To Be Reviewed\', \'To Be Processed\') and Container_Port_Name__c != \'AUADL\' and Container_Link_Status__c != \'Do Not Process\' and Is_Latest__c = True and ACFS_EDO_OCR_Status__c != \'Not To Be Processed\' and CreatedDate >= LAST_N_DAYS:10';
       return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<ACFS_EDO_Container__c> edoRecords){
        System.debug('Query>>>>>>>>>>'+ edoRecords );

        List<ACFS_EDO_Container__c> reviewedRecordsToUpdate = new List<ACFS_EDO_Container__c>();
        List<ACFS_EDO_Container__c> existingProcessedRecordsToUpdate = new List<ACFS_EDO_Container__c>();
        List<ACFS_EDO_Container__c> recordsToUpdate = new List<ACFS_EDO_Container__c>();

        for(ACFS_EDO_Container__c  containerRec : edoRecords){
           if(containerRec.EDO_PIN_Validation_Status__c == 'To Be Reviewed'){
            containerRec.EDO_PIN_Validation_Status__c = 'To Be Processed';
            reviewedRecordsToUpdate.add(containerRec);
            System.debug('reviewedRecordsToUpdate>>>>>>>>>'+ reviewedRecordsToUpdate);
           }else if(containerRec.EDO_PIN_Validation_Status__c == 'To Be Processed'){
            containerRec.EDO_PIN_Validation_Status__c = 'To Be Reviewed';
            existingProcessedRecordsToUpdate.add(containerRec);
            System.debug('existingProcessedRecordsToUpdate>>>>>>>>>'+ existingProcessedRecordsToUpdate);
           }
       }
       if(!reviewedRecordsToUpdate.isEmpty()){
        recordsToUpdate.addAll(reviewedRecordsToUpdate);
       }
       if(!existingProcessedRecordsToUpdate.isEmpty()){
        recordsToUpdate.addAll(existingProcessedRecordsToUpdate);
       }
       

       try{
          Database.update(recordsToUpdate, false);
          System.debug('recordsToUpdate>>>>>>>>>'+ recordsToUpdate);
       }catch(Exception exp) {
          UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'EDOPIN_StatusUpdateBatch','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
          UTIL_Logging.logException(exLog); 
       }

       for(ACFS_EDO_Container__c  containerRec: existingProcessedRecordsToUpdate){
            if(containerRec.EDO_PIN_Validation_Status__c == 'To Be Reviewed'){
            containerRec.EDO_PIN_Validation_Status__c = 'To Be Processed';
            }
        }
        try{
            Database.update(existingProcessedRecordsToUpdate, false);
            System.debug('existingProcessedRecordsToUpdatetry>>>>>>>>>'+ existingProcessedRecordsToUpdate);
        }catch(Exception exp) {
           UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'EDOPIN_StatusUpdateBatch','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
           UTIL_Logging.logException(exLog); 
       }
        
    }
    global void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }    
}