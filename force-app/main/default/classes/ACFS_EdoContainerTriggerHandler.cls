public class ACFS_EdoContainerTriggerHandler implements ITriggerHandler {
// Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {
        if(!TriggerSettings__c.getInstance().EDO_Container_Trigger_Disabled__c) {
			return TriggerDisabled;
        }else{
            return True;
        }

    }
 
    public void BeforeInsert(List<SObject> newItems) {
    }
 
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {}
 
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
 
    public void AfterInsert(Map<Id, SObject> newItems) {
        ACFS_EdoContainerService.linkEDOContainer(newItems.keySet());
    }
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
          if(ACFS_EdoContainerService.isFirstTime && !System.isQueueable() && !System.isBatch()){
              ACFS_EdoContainerService.isFirstTime = false;
              ACFS_EdoContainerService.linkEDOContainer(newItems.keySet());
          }
    }
 	
    public void AfterDelete(Map<Id, SObject> oldItems) {
    }
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {
    }
}