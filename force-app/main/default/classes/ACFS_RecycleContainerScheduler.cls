public with sharing class ACFS_RecycleContainerScheduler  implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
	  List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_RecycleContainerBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      if(executeBatchJob) Database.executeBatch(new ACFS_RecycleContainerBatchJob(),20);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
        String title = Test.isRunningTest()? 'ACFS_RecycleContainerSchedulerTest': 'ACFS_RecycleContainerScheduler' ;   
        System.schedule(title + '-00',  '0 0 21 * * ? *', new ACFS_RecycleContainerScheduler());
     
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_RecycleContainerScheduler%']){
            system.abortJob(job.Id );
        }
	}
}