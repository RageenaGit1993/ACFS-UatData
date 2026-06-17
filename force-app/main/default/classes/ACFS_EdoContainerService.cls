/**
 * @description       : Service class for ACFS_EDO_Container__c
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-28-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-28-2021   TQDev   Initial Version
**/
public class ACFS_EdoContainerService {
    //Used for stopping recursive trigger
    public static Boolean isFirstTime = true;
    
    public static void linkEDOContainer (Set<Id> mapEdoContainerIds){
        
    //Addiing the additional check to make sure not to fire 'ACFS_LinkEDOAndContainerQueueable' unnecessarily
	List<ACFS_EDO_Container__c> listContainers = [SELECT Id, Container_Number__c, Container_Link_Status__c  
                                                                      FROM ACFS_EDO_Container__c 
                                                                      WHERE Id IN : mapEdoContainerIds and Container_Link_Status__c NOT IN ('Linked','Do Not Process') ]; 
        

        //Trigger the  ACFS_LinkEDOAndContainerQueueable only if size is greater than zero
        
        if(!listContainers.isEmpty() && listContainers.size() > 0){
           System.enqueuejob(new ACFS_LinkEDOAndContainerQueueable(mapEdoContainerIds));   
        }  
        
    }
}