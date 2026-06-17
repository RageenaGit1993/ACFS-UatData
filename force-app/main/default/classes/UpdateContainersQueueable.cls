public class UpdateContainersQueueable implements Queueable{
 public String orderId;
 public String containerId;

    public UpdateContainersQueueable(String orderId,String containerId){
        this.orderId = orderId;
        this.containerId = containerId;
    }

    public void execute(QueueableContext qc){
        System.debug(orderId); 
        System.debug(containerId); 
        String fieldsToCopy = Label.CONTAINER_FIELDS_TO_COPY_1;       
        List<String> fromId = new List<String>{this.containerId};
        String soql = 'Select ' + fieldsToCopy + ' FROM ACFS_Container__c where id=:fromId';
        
        //Get Container to copy from
        List<ACFS_Container__c> containersFromList = Database.query(soql);
        
        //If List is not empty
        if(!containersFromList.isEmpty()){
            
            //Get the first container - List should return only one container
            ACFS_Container__c copyFromContainer = (ACFS_Container__c)containersFromList.get(0);
            
            if(copyFromContainer!=null){
                
                //Get the list of other container(id) related to the order except the one we are copying from
                List<ACFS_Container__c> containersToList= [select id from ACFS_Container__c where 
                                                          			Order__c =:orderId and 
                                                          			id!=:containerId];
                if(!containersToList.isEmpty()){
                    
                    //Loop throrough this list
                    //Clone the from container
                    //change the id on the clone
                    List<ACFS_Container__c> containersToUpdateList = new List<ACFS_Container__c>();
                    
                    for(ACFS_Container__c toContainer : containersToList){
                        ACFS_Container__c clonedContainer  = copyFromContainer.clone(false, false, false, false);
						clonedContainer.id = toContainer.Id;
                        containersToUpdateList.add(clonedContainer);
                    }
                    
                    //Sync the containers
                    try{
                        Database.update(containersToUpdateList, false);
                    }Catch(Exception ex){
                        System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                        UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'UpdateContainersQueueable', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                        UTIL_Logging.logException(exLog);  
                    }
                    
                }
            }
        }
    }

}