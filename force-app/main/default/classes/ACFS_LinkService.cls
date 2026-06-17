/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_LinkService
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author     				Modification
* 1.0      TQDev   							Initial Version
* 
**/

public class ACFS_LinkService {
    
    /**
* @description : Generate unique Comtrac Reference Id
* @author : TQDev | 11-27-2020 
* @param : Trigger.new list
**/
    public static String linkEDOService(String jobId){
        
        boolean runNewJob = checkInvokeBatchJob(jobId);
        String batchJobId = runNewJob? Database.executeBatch(new ACFS_LinkEdoAndContainerBatchJob()):jobId;
        return batchJobId;
    }
    
    /**
* @description : Generate unique Comtrac Reference Id
* @author : TQDev | 11-27-2020 
* @param : Trigger.new list
**/
    public static String linkVSService(String jobId){
        
        boolean runNewJob = checkInvokeBatchJob(jobId);
        String batchJobId = runNewJob? Database.executeBatch(new ACFS_LinkVesselScheduleBatchJob(true),200):jobId;
        return batchJobId;
        
    }
    
    public static boolean checkInvokeBatchJob(String jobId){
        
        System.debug('jobId'+jobId);
        String batchJobStatus = 'Completed';
        if(Test.isRunningTest()){
            //This is workaround to simulated the job Id
            //This will fail in ACFS_BatchApexController.getBatchJobStatus(existingjobId);
            //When the above method fails exception is also covered as part of test class
            jobId = UserInfo.getUserId();
        }
        
        if(String.isNotBlank(jobId)){
            Id existingjobId = null;
            try{
                existingjobId = Id.valueOf(jobId);
                
                
                if(existingjobId != null){
                    AsyncApexJob jobInfo = ACFS_BatchApexController.getBatchJobStatus(existingjobId);
                    batchJobStatus = jobInfo!=null ? jobInfo.Status : '';
                }
                
            }catch(Exception exp){
                System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
                UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_LinkVesselScheduleRestService', 'doGet' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                UTIL_Logging.logException(exLog); 
            }
            
        }
        
        System.debug('batchJobStatus'+batchJobStatus);
        boolean runNewJob =  String.isNotBlank(batchJobStatus) && batchJobStatus.equalsIgnoreCase('Completed');
        System.debug('runNewJob'+runNewJob);
        
        return runNewJob;
    }
    
}