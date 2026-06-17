/**
 * @description       : Create 
 * @author            : TQDev
 * @TestClass		  : ACFS_StagingContainerServiceTest
 * @group             : 
 * @last modified on  : 11-30-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev   							Initial Version
**/
public class ACFS_StagingContainerService {
	
    /**
    * @description : Generate unique Comtrac Reference Id
    * @author : TQDev | 11-27-2020 
    * @param : Trigger.new list
    **/
    public static void createComtracIdForStagingContainer(List<Staging_Container__c> listStagingConRecs){
        for(Staging_Container__c stagingConRec : listStagingConRecs){
            stagingConRec.Comtrac_Ref_Id__c = ACFS_Utilities.getUUID(stagingConRec.Container_No__c);
        }
    }
    
    /**
    * @description : Get set of Trigger.new ids and call future method
    * @author : TQDev | 11-30-2020 
    * @param : Trigger.New Map
    **/
    public static void processAndCreateCESForStagingCon(Map<Id, SObject> mapStagingRecs){
    	createCESRecordForStagingCon(mapStagingRecs.keySet());
    }
    
    /**
    * @description : Future method to create Container Event Summary and link container event summary to Staging Container
    * @author : TQDev | 11-30-2020 
    * @param : Stating Container Ids
    **/
    @Future
    public static void createCESRecordForStagingCon(Set<Id> stagingContainerIds){
        try{
            List<ACFS_Container_Event_Summary__c> listCESToCreate = new List<ACFS_Container_Event_Summary__c>();
            Set<Id> setCESIds = new Set<Id>();
            List<Staging_Container__c> listStagingConToUpdate = new List<Staging_Container__c>();
            Map<Id, Staging_Container__c> mapCESStagingCon = new Map<Id, Staging_Container__c>();
            Map<Id, Staging_Container__c> mapStagingContainer = new Map<Id, Staging_Container__c>([SELECT Id, Container_No__c, Staging_Order__r.Customer_Order_Reference__c , 
                                                                                                   Staging_Order__r.Customer_Id__c, Comtrac_Ref_Id__c,Container_Event_Summary__c,
                                                                                                   Discharge_Port__c 
                                  FROM Staging_Container__c WHERE Id IN : stagingContainerIds]); 
            for(Id stagingConId : mapStagingContainer.keySet() ){
                Staging_Container__c stagingConRec = mapStagingContainer.get(stagingConId);
                //Check if Container Event Summary Record is present for the container 
                If(String.isBlank(stagingConRec.Container_Event_Summary__c)){
                    ACFS_Container_Event_Summary__c newCESRec = new ACFS_Container_Event_Summary__c();
                    newCESRec.Container_Number__c = stagingConRec.Container_No__c;
                    newCESRec.Order_Ref_Number__c = stagingConRec.Staging_Order__r.Customer_Order_Reference__c;
                    newCESRec.CC_Customer_Code__c = stagingConRec.Staging_Order__r.Customer_Id__c;
                    newCESRec.Comtrac_Ref_Id__c   = stagingConRec.Comtrac_Ref_Id__c;
                    newCESRec.Linked_Parent__c    = ACFS_Constants.PICKLIST_VALUE_STAGINGCON;
                    newCESRec.Linked_ParentRecordId__c = stagingConRec.Id;
                    newCESRec.Linked_Parent_Record_Port_Name__c = stagingConRec.Discharge_Port__c;
                    listCESToCreate.add(newCESRec);
                }
            }
            System.debug('----->ListCESToCreate:' + listCESToCreate);
            //System.debug('----->mapCESContainer:' + mapCESContainer);
            if(listCESToCreate.size()>0){
                List<Database.SaveResult> insertResults = Database.insert(listCESToCreate, false);
                for(Integer i=0;i<insertResults.size();i++){
                    if (insertResults.get(i).isSuccess()){
                        setCESIds.add(insertResults.get(i).getId());
                    }else if (!insertResults.get(i).isSuccess()){
                        // DML operation failed
                        UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(insertResults.get(i), ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                        UTIL_Logging.logException(exLog);
                    }
                    System.debug('----->Set Ids:' + setCESIds);
                 }                 
                for(ACFS_Container_Event_Summary__c CESRec : [SELECT Id,Linked_ParentRecordId__c
                                                              FROM ACFS_Container_Event_Summary__c 
                                                              WHERE Id IN : setCESIds]){
                    System.Debug('----->CESRec:' + CESRec);
                    Staging_Container__c stagingConToUpdate = new Staging_Container__c();
                    stagingConToUpdate = mapStagingContainer.get(CESRec.Linked_ParentRecordId__c);
                    stagingConToUpdate.Container_Event_Summary__c = CESRec.Id;
                    System.Debug('----->Staging ContainerToUpdate:' + stagingConToUpdate);
                    listStagingConToUpdate.add(stagingConToUpdate);                                              
                }
                //update listContainerToUpdate;
                If(listStagingConToUpdate.size()>0){
                    System.debug('----->ListStagingContainerToUpdate:' + listStagingConToUpdate);
                	List<Database.SaveResult> updateResults = Database.update(listStagingConToUpdate, false);
                    for (Database.SaveResult sr : updateResults) {
                    	if (!sr.isSuccess()) {
                        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_STAGINGCON_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                            UTIL_Logging.logException(exLog);  
                        }
        		    }                	  
                }                                   
            }            
        }catch(Exception ex) {
        	System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_STAGINGCON_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog);            
        }               
	}    
}