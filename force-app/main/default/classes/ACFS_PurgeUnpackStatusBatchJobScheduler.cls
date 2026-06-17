public with sharing class ACFS_PurgeUnpackStatusBatchJobScheduler implements Schedulable{ 

    public void execute(SchedulableContext ctx){
      
        List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_PurgeUnpackStatusBatchJob' and 
                                      status = 'Processing' order by createddate desc LIMIT 1];   
        boolean executeBatchJob = jobList.isEmpty();
          
        if(executeBatchJob) Database.executeBatch(new ACFS_PurgeUnpackStatusBatchJob(),200);
      }
      
     
      public static void run(boolean isStart){
          if(isStart){
              
          String title = Test.isRunningTest()? 'ACFS_PurgeUnpackStatusBatchJobSchedulerTest': 'ACFS_PurgeUnpackStatusBatchJobScheduler' ;   
          System.schedule(title ,  '0 0 6 1/1 * ? *', new ACFS_PurgeUnpackStatusBatchJobScheduler());
          return;
          }
          for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_PurgeUnpackStatusBatchJobScheduler%']){
              system.abortJob(job.Id );
          }
      }
}