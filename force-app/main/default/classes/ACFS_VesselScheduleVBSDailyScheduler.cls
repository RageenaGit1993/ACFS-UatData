/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_VesselScheduleVBSScheduler
* @group             : 
* @last modified on  : 02-02-2022
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   11-27-2020   TQDev   							Initial Version
**/
public class ACFS_VesselScheduleVBSDailyScheduler implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
	  List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_VesselScheduleVBSDailyBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      if(executeBatchJob) Database.executeBatch(new ACFS_VesselScheduleVBSDailyBatchJob(),200);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
        String title = Test.isRunningTest()? 'ACFS_VesselScheduleVBSDailySchedulerTest': 'ACFS_VesselScheduleVBSDailyScheduler' ;   
        System.schedule(title + '-00',  '0 0 22 * * ? *', new ACFS_VesselScheduleVBSDailyScheduler());
     
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_VesselScheduleVBSDailyScheduler%']){
            system.abortJob(job.Id );
        }
	}
}