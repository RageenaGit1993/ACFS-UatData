public with sharing class ACFS_YardContainerCalculatorScheduler implements Schedulable{ 
    
    public void execute(SchedulableContext ctx){
      
        List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_YardContainerTotalBatchJob' and 
                                      status = 'Processing' order by createddate desc LIMIT 1];   
        boolean executeBatchJob = jobList.isEmpty();
          
        if(executeBatchJob) Database.executeBatch(new ACFS_YardContainerTotalBatchJob(),200);
      }
      
     
      public static void run(boolean isStart){
          if(isStart){
              
          String title = Test.isRunningTest()? 'ACFS_YardContainerCalculatorSchedulerTest': 'ACFS_YardContainerCalculatorScheduler' ;   
          //System.schedule(title + '-00',  '0 00 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-05',  '0 05 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-10',  '0 10 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          System.schedule(title +'-15',  '0 15 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-20',  '0 20 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-25',  '0 25 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-30',  '0 30 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-35',  '0 35 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-40',  '0 40 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-45',  '0 45 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-50',  '0 50 * * * ?', new ACFS_YardContainerCalculatorScheduler());
          //System.schedule(title +'-55',  '0 55 * * * ?', new ACFS_YardContainerCalculatorScheduler());            
              
              return;
          }
          for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_YardContainerCalculatorScheduler%']){
              system.abortJob(job.Id );
          }
      }
}