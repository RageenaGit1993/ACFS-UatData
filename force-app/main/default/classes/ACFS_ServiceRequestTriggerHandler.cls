public class ACFS_ServiceRequestTriggerHandler implements ITriggerHandler{
/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 14-01-2022
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   14-01-2022   TQDev   Initial Version
**/

// Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {  
        if(!TriggerSettings__c.getInstance().Service_Request_Trigger_Disabled__c) {
			return TriggerDisabled;
        }else{
            return True;
        }
        
    }
 
    public void BeforeInsert(List<SObject> newItems) {
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems,null);
    }
 
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems.values(),oldItems);
    } 
 
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
 
    public void AfterInsert(Map<Id, SObject> newItems) {}
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
 	
    public void AfterDelete(Map<Id, SObject> oldItems) {}
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {}
}