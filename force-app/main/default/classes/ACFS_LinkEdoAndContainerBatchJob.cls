public class ACFS_LinkEdoAndContainerBatchJob implements Database.Batchable<sObject>, Database.Stateful {
	public Integer recordsProcessed = 0;
     public String whereClause = ' ';
    
    public ACFS_LinkEdoAndContainerBatchJob(){
        
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
            
       String soql = ' SELECT Id, Container_Number__c, Container_Link_Status__c, Processed_Date_Time__c FROM ACFS_EDO_Container__c ';
            
        	this.whereClause = Label.LINK_EDO_CONTAINER_WHERE_CLAUSE;
                
            if(String.isNotBlank(this.whereClause)){
                soql += ' ' + this.whereClause + ' ';
            }
        
        System.debug('@soql'+soql);
         Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;
    }
    
    public void execute(Database.BatchableContext bc, List<ACFS_EDO_Container__c> scope){
        
		System.debug('@scope'+JSON.serialize(scope));
        
        //Create Map of EDO Container
        Map<Id, ACFS_EDO_Container__c> mapEDOContainerToProcess = new Map<Id, ACFS_EDO_Container__c>(scope);
        	System.debug('@mapEDOContainerToProcess'+JSON.serialize(mapEDOContainerToProcess));
        
        //Create Set of EDo container ids to process // this done to make sure constructor does not fail
        Set<Id> mapEdoContainersIds = mapEDOContainerToProcess.keySet();
            System.debug('@mapEdoContainersIds'+JSON.serialize(mapEdoContainersIds));
        
        //Get The Container number on edo record
        List<String> listContainerNos = new List<String>();
        Map<String, ACFS_EDO_Container__c> mapEDOByContainerNumber = new Map<String, ACFS_EDO_Container__c>();
        
        for(ACFS_EDO_Container__c edoContainerRec : mapEDOContainerToProcess.Values()){
            
            listContainerNos.add(edoContainerRec.Container_Number__c);
            
            mapEDOByContainerNumber.put(edoContainerRec.Container_Number__c,edoContainerRec); 
        }      
           System.debug('@listContainerNos'+JSON.serialize(listContainerNos));
 		//Create Instance of ACFS_LinkEdoAndContainerQueueable        
        ACFS_LinkEdoAndContainerQueueable linkEdoContainers = new ACFS_LinkEdoAndContainerQueueable(mapEdoContainersIds);
        //Assign Map
        linkEdoContainers.mapEDOContainerToProcess = mapEDOContainerToProcess;
        //Assign List
        linkEdoContainers.listContainerNos = listContainerNos;
        //assign map of edo by container number
        linkEdoContainers.mapEDOByContainerNumber = mapEDOByContainerNumber;
        
        //Call Linking logic which is centralized
       linkEdoContainers.linkEDOWithContainer();
        
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug(recordsProcessed + ' records processed. Shazam!');
    }
}