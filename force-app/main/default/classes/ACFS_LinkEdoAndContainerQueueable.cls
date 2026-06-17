/**
 * @description       : Queueable class to link EDO Container with container record in after insert context.
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-01-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author  Modification
 * 1.0   01-28-2021   TQDev   Initial Version
 * 2.0   02-01-2021   TQDev   Reset old edo container recs
**/
public class ACFS_LinkEdoAndContainerQueueable implements Queueable {
    
    public Set<Id> setEdoContainersIdsToProcess = new Set<Id>();    
    public Map<Id,ACFS_EDO_Container__c> mapEDOContainerToProcess = new Map<Id,ACFS_EDO_Container__c>();    
    public Map<String, ACFS_EDO_Container__c> mapEDOByContainerNumber = new Map<String, ACFS_EDO_Container__c>();
    public List<String> listContainerNos = new List<String>();
    public List<ACFS_Container__c> listContainersToProcess = new List<ACFS_Container__c>();
    Map<String, ACFS_Container__c> mapContainerByContainerNo = new Map<String, ACFS_Container__c>();
    Map<String, Integer> mapContainerNoByCount = new Map<String, Integer>();
    
   public Map<Id,ACFS_EDO_Container__c> mapEDOContainerToUpdate = new Map<Id,ACFS_EDO_Container__c>();
   public Map<Id,ACFS_Container__c> mapContainerToToUpdate = new Map<Id,ACFS_Container__c>();
        
    /**
    * @description : Constructor to set Edo container Ids. 
    * @author : TQDev | 01-28-2021 
    * @param : ACFS_EDO_Container__c Ids
    **/
    public ACFS_LinkEdoAndContainerQueueable(Set<Id> mapEdoContainersIds){
        this.setEdoContainersIdsToProcess = mapEdoContainersIds;
    }
    
    /**
    * @description : Get container numbers from ACFS_EDO_Container__c and link Containers.
    * @author : TQDev | 01-28-2021 
    * @param : 
    **/
    public void execute(QueueableContext context) {
        
        mapEDOContainerToProcess = new Map<Id,ACFS_EDO_Container__c>([SELECT Id, Container_Number__c, Container_Link_Status__c,Processed_Date_Time__c   
                                                                      FROM ACFS_EDO_Container__c 
                                                                      WHERE Id IN : setEdoContainersIdsToProcess order by CreatedDate asc]); 
        
        
            
        for(ACFS_EDO_Container__c edoContainerRec : mapEDOContainerToProcess.Values()){
            String linkStatus = edoContainerRec.Container_Link_Status__c;
            if(String.isBlank(linkStatus) || (String.isnotBlank(linkStatus) && (linkStatus != 'Linked' || linkStatus != 'Do Not Process'))){
                listContainerNos.add(edoContainerRec.Container_Number__c);
            } 
            
            //Add the edo to map
            mapEDOByContainerNumber.put(edoContainerRec.Container_Number__c,edoContainerRec); 
        }    
        
        if(listContainerNos.size() > 0){
            linkEDOWithContainer(); 
        }        
        System.debug('-----> Container Numbers: ' + listContainerNos );        
    }  
    
    /**
    * @description : Get containers, link EDO container record and set it as IsLatest, unset IsLatest in old linked edo container records
    * @author : TQDev | 01-28-2021 
    * @param : 
    **/
    public void linkEDOWithContainer(){
        try{            
            listContainersToProcess = [SELECT Id, Name, Job_Type__c, (SELECT Id,Is_Latest__c FROM ACFS_EDO_Containers__r)
                                       FROM ACFS_Container__c
                                       WHERE Name IN : listContainerNos AND Closed__c = FALSE AND CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED')];
            
            for(ACFS_Container__c conRec : listContainersToProcess){
                if(conRec.Job_Type__c == 'Import'){ // AP-922 - Trigger only for Import Containers
                    mapContainerByContainerNo.put(conRec.Name, conRec);
                    if(mapContainerNoByCount.containsKey(conRec.Name)){
                        mapContainerNoByCount.put(conRec.Name, mapContainerNoByCount.get(conRec.Name)+1 );
                    }else{
                        mapContainerNoByCount.put(conRec.Name, 1);
                    }
                }
            }
            
            System.debug('-----> mapContainer Count:' + mapContainerNoByCount);
            System.debug('-----> mapContainerByContainerNo:' + mapContainerByContainerNo);
            
            
            for(ACFS_EDO_Container__c edoContainerRec : mapEDOByContainerNumber.Values()){
                ACFS_Container__c  containerRec = new ACFS_Container__c();
                DateTime now = System.now();
                
                if(mapContainerNoByCount.containsKey(edoContainerRec.Container_Number__c) && (mapContainerNoByCount.get(edoContainerRec.Container_Number__c) == 1)){                    
                    
                    edoContainerRec.Container_Link_Status__c = ACFS_Constants.PICKLIST_VALUE_EDOCONTAINER_LINKED;
                    edoContainerRec.ACFS_Container__c =  mapContainerByContainerNo.get(edoContainerRec.Container_Number__c).Id;
                    edoContainerRec.Is_Latest__c      = True;
                    edoContainerRec.Container_Linked_Date_Time__c = now;
                    
                    if((mapContainerByContainerNo.get(edoContainerRec.Container_Number__c).ACFS_EDO_Containers__r).size() > 0){
                        for(ACFS_EDO_Container__c edoConRec : (mapContainerByContainerNo.get(edoContainerRec.Container_Number__c).ACFS_EDO_Containers__r) ){
                            if(edoConRec.Id != edoContainerRec.Id && edoConRec.Is_Latest__c == True){
                                edoConRec.Is_Latest__c = False;
                                mapEDOContainerToUpdate.put(edoConRec.Id, edoConRec);                                
                            }
                        }
                    }
                    
                    System.debug('----->Linked EDO Containers size: '+ (mapContainerByContainerNo.get(edoContainerRec.Container_Number__c).ACFS_EDO_Containers__r).size());
                    containerRec = mapContainerByContainerNo.get(edoContainerRec.Container_Number__c);
                    containerRec.EDO_for_Container__c = edoContainerRec.Id;
                    containerRec.EDO_For_Container_Linked_Date_Time__c = now;
                    containerRec.EDO_Review_Status__c = 'Not Reviewed';
                    
                    mapContainerToToUpdate.put(containerRec.Id, containerRec);
                    
                }else if(mapContainerNoByCount.containsKey(edoContainerRec.Container_Number__c) && (mapContainerNoByCount.get(edoContainerRec.Container_Number__c)>1)){
                    edoContainerRec.Container_Link_Status__c = ACFS_Constants.PICKLIST_VALUE_EDOCONTAINER_MULTIPLE;
                }else{
                    edoContainerRec.Container_Link_Status__c = ACFS_Constants.PICKLIST_VALUE_EDOCONTAINER_NONE;
                }
                
                //Set Time stamp for edo processing
                if(System.isBatch()) edoContainerRec.Processed_Date_Time__c = now;
                mapEDOContainerToUpdate.put(edoContainerRec.Id,edoContainerRec);
                System.debug('-----> EDO Containers To update:' + mapEDOContainerToUpdate);
            }            
            if(mapEDOContainerToUpdate.size()>0){               
				Database.update(mapEDOContainerToUpdate.values(), false);
            }
            if(mapContainerToToUpdate.size()>0){              
                Database.update(mapContainerToToUpdate.values(), false);                
            }
        }catch(Exception exp){
            System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, ACFS_Constants.CLASSNAME_LINKEDO_ERROR, ACFS_Constants.METHODNAME_LINKEDO_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog); 
        }        
    }
    
}