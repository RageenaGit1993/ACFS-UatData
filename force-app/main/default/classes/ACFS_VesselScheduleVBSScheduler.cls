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
public class ACFS_VesselScheduleVBSScheduler implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
	  List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_VesselScheduleVBSBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      if(executeBatchJob) Database.executeBatch(new ACFS_VesselScheduleVBSBatchJob(),200);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
        String title = Test.isRunningTest()? 'ACFS_VesselScheduleVBSSchedulerTest': 'ACFS_VesselScheduleVBSScheduler' ;   
        System.schedule(title + '-00',  '0 00 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-05',  '0 05 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-10',  '0 10 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        System.schedule(title +'-15',  '0 15 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-20',  '0 20 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-25',  '0 25 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        System.schedule(title +'-30',  '0 30 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-35',  '0 35 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-40',  '0 40 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        System.schedule(title +'-45',  '0 45 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-50',  '0 50 * * * ?', new ACFS_VesselScheduleVBSScheduler());
        //System.schedule(title +'-55',  '0 55 * * * ?', new ACFS_VesselScheduleVBSScheduler());            
            
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_VesselScheduleVBSScheduler%']){
            system.abortJob(job.Id );
        }
	}
}