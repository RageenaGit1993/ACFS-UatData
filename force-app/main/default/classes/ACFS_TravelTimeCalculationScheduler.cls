public class ACFS_TravelTimeCalculationScheduler implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
      List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_TravelTimeCalculationBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      String calloutDeveloperName = 'TT'+UserInfo.getOrganizationId();
      if(executeBatchJob) Database.executeBatch(new ACFS_TravelTimeCalculationBatchJob(calloutDeveloperName),200);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
            String title = Test.isRunningTest()? 'ACFS_TravelTimeCalculationSchedulerTest': 'ACFS_TravelTimeCalculationScheduler' ;   
            String cronExp = '';
            
            for(integer i=0;i<60;i++){
                cronExp = '0 '+ i +' * * * ?';
                System.schedule(title +'-'+i,  cronExp, new ACFS_TravelTimeCalculationScheduler());
                i += 4;
            }    
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_TravelTimeCalculationScheduler%']){
            system.abortJob(job.Id );
        }
    }
}