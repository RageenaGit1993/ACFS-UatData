/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_RouteDetailsScheduler
* @group             : 
* @last modified on  : 02-02-2022
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   11-27-2020   TQDev   							Initial Version
**/
public class ACFS_RouteDetailsScheduler implements Schedulable{ 
    public void execute(SchedulableContext ctx){
      
	  List<AsyncApexJob> jobList = [select Id from AsyncApexJob where ApexClass.Name = 'ACFS_RouteDetailsBatchJob' and 
                                    status = 'Processing' order by createddate desc LIMIT 1];   
      boolean executeBatchJob = jobList.isEmpty();
        
      String calloutDeveloperName = 'X'+UserInfo.getOrganizationId();
      if(executeBatchJob) Database.executeBatch(new ACFS_RouteDetailsBatchJob(calloutDeveloperName),50);
    }
    
   
    public static void run(boolean isStart){
        if(isStart){
            
        	String title = Test.isRunningTest()? 'ACFS_RouteDetailsSchedulerTest': 'ACFS_RouteDetailsScheduler' ;   
        	String cronExp = '';
            
        	for(integer i=0;i<60;i++){
            	cronExp = '0 '+ i +' * * * ?';
        		System.schedule(title +'-'+i,  cronExp, new ACFS_RouteDetailsScheduler());
        	}    
            return;
        }
        for(CronTrigger job:[select Id from CronTrigger where  CronJobDetail.Name like 'ACFS_RouteDetailsScheduler%']){
            system.abortJob(job.Id );
        }
	}
}