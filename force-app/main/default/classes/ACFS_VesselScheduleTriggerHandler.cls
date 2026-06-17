/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 03-01-2021
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-02-2021   TQDev   Initial Version
**/
public class ACFS_VesselScheduleTriggerHandler implements ITriggerHandler{
// Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {        
        if(!TriggerSettings__c.getInstance().Vessel_Schedule_Trigger_Disabled__c) {
			return TriggerDisabled;
        }else{
            return True;
        }
        
    }
 
    public void BeforeInsert(List<SObject> newItems) {
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems,null);
        ACFS_VesselScheduleService.updateVesselScheduleName(newItems);
    }
 
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems.values(),oldItems);
        ACFS_VesselScheduleService.calculateBusinessDay(newItems.values(),oldItems);
        ACFS_VesselScheduleService.updateVesselScheduleName(newItems.values());
    } 
 
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
 
    public void AfterInsert(Map<Id, SObject> newItems) {}
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
 	
    public void AfterDelete(Map<Id, SObject> oldItems) {}
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {}
}