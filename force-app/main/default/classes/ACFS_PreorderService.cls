/**
 * @description       : Create 
 * @author            : TQDev
 * @TestClass		  : ACFS_PreorderServiceTest
 * @group             : 
 * @last modified on  : 11-30-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev   							Initial Version
**/
public class ACFS_PreorderService {
	
    /**
    * @description : Generate unique Comtrac Reference Id
    * @author : TQDev | 11-27-2020 
    * @param : Trigger.new list
    **/
    public static void createComtracIdForPreorder(List<Preorder__c> listPreorderRecs){
        for(Preorder__c preorderRec : listPreorderRecs){
            preorderRec.Comtrac_Ref_Id__c = ACFS_Utilities.getUUID(preorderRec.Container_Number__c);
        }
    }
    
    /**
    * @description : Get set of Trigger.new ids and call future method
    * @author : TQDev | 11-30-2020 
    * @param : Trigger.New Map
    **/
    public static void processAndCreateCESForPreorder(Map<Id, SObject> mapPreorderRecs){
    	createCESRecordForPreorder(mapPreorderRecs.keySet());
    }
    
    /**
    * @description : Future method to create Container Event Summary and link container event summary to Preorder
    * @author : TQDev | 11-30-2020 
    * @param : Preorder Ids
    **/
    @Future
    public static void createCESRecordForPreorder(Set<Id> preOrderIds){
        try{
            List<ACFS_Container_Event_Summary__c> listCESToCreate = new List<ACFS_Container_Event_Summary__c>();
            Set<Id> setCESIds = new Set<Id>();
            List<Preorder__c> listPreOrderToUpdate = new List<Preorder__c>();
            Map<Id, Preorder__c> mapCESPreorder = new Map<Id, Preorder__c>();
            Map<Id, Preorder__c> mapPreOrder = new Map<Id, Preorder__c>([SELECT Id, Container_Number__c, Customer_Order_Reference__c , 
                                                                         Customer_Name__c, Comtrac_Ref_Id__c,Container_Event_Summary__c, Final_Port__c  
                                  FROM Preorder__c WHERE Id IN : preOrderIds]); 
            for(Id preOrderId : mapPreOrder.keySet() ){
                PreOrder__c preorderRec = mapPreOrder.get(preOrderId);
                //Check if Container Event Summary Record is present for the container 
                If(String.isBlank(preorderRec.Container_Event_Summary__c)){
                    ACFS_Container_Event_Summary__c newCESRec = new ACFS_Container_Event_Summary__c();
                    newCESRec.Container_Number__c = preorderRec.Container_Number__c;
                    newCESRec.Order_Ref_Number__c = preorderRec.Customer_Order_Reference__c;
                    newCESRec.CC_Customer_Code__c = preorderRec.Customer_Name__c;
                    newCESRec.Comtrac_Ref_Id__c   = preorderRec.Comtrac_Ref_Id__c;
                    newCESRec.Linked_Parent__c    = ACFS_Constants.PICKLIST_VALUE_PREORDER;
                    newCESRec.Linked_ParentRecordId__c = preorderRec.Id;
                    newCESRec.Linked_Parent_Record_Port_Name__c = preorderRec.Final_Port__c;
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
                    Preorder__c preorderToUpdate = new Preorder__c();
                    preorderToUpdate = mapPreorder.get(CESRec.Linked_ParentRecordId__c);
                    preorderToUpdate.Container_Event_Summary__c = CESRec.Id;
                    System.Debug('----->Staging ContainerToUpdate:' + preorderToUpdate);
                    listPreOrderToUpdate.add(preorderToUpdate);                                              
                }
                //update listContainerToUpdate;
                If(listPreOrderToUpdate.size()>0){
                    System.debug('----->ListStagingContainerToUpdate:' + listPreOrderToUpdate);
                	List<Database.SaveResult> updateResults = Database.update(listPreOrderToUpdate, false);
                    for (Database.SaveResult sr : updateResults) {
                    	if (!sr.isSuccess()) {
                        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_PREORDER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                            UTIL_Logging.logException(exLog);  
                        }
        		    }                	  
                }                                   
            }            
        }catch(Exception ex) {
        	System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_PREORDER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog);            
        }               
	}    
    
}