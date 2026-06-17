public class ACFS_NotificationEmailQueueable implements Queueable{
    public List<Id> containerIds = new List<Id>();
    public String notificationType = '';
    
       
    public ACFS_NotificationEmailQueueable(List<Id> containers, String notificationType){
        this.containerIds = containers;
        this.notificationType = notificationType;
    }
    

    
    public void execute(QueueableContext qc){
        
       
        //Sync the containers
        try{
            if(containerIds!=null && !containerIds.isEmpty()){
                Database.executeBatch(new ACFS_NotificationEmailBatchJob(containerIds, notificationType), 200);
            }
			
           // 
        }Catch(Exception ex){
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_NotificationEmailQueueable', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);  
        }
        
    }
    
}