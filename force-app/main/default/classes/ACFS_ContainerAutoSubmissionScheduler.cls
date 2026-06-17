/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_ContainerServiceTest
* @group             : 
* @last modified on  : 10-18-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   11-27-2020   TQDev   							Initial Version
* 2.0	 02-16-2020   TQDev								Update CES Timezone method
**/
public class ACFS_ContainerAutoSubmissionScheduler implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
	  List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_ContainerAutoSubmissionBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      if(executeBatchJob) Database.executeBatch(new ACFS_ContainerAutoSubmissionBatchJob(),200);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
        System.schedule('ACFS_ContainerAutoSubmissionScheduler-00',  '0 00 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-05',  '0 05 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-10',  '0 10 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-15',  '0 15 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-20',  '0 20 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-25',  '0 25 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        System.schedule('ACFS_ContainerAutoSubmissionScheduler-30',  '0 30 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-35',  '0 35 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-40',  '0 40 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-45',  '0 45 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-50',  '0 50 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
        //System.schedule('ACFS_ContainerAutoSubmissionScheduler-55',  '0 55 * * * ?', new ACFS_ContainerAutoSubmissionScheduler());
            
            
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_ContainerAutoSubmissionScheduler%']){
            system.abortJob(job.Id );
        }
	}
}