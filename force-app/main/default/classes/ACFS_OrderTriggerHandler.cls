public class ACFS_OrderTriggerHandler implements ITriggerHandler
{
	// Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {
        if(!TriggerSettings__c.getInstance().Order_Trigger_Disabled__c) {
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
          ACFS_OrderContainerEventService.updateStatusFields(newItems,oldItems);
    }
 
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
 
    public void AfterInsert(Map<Id, SObject> newItems) {
       // ACFS_FormulaShare_Service.processFormulaShare();   
    }
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        //ACFS_FormulaShare_Service.processFormulaShare();   
    }
 	
    public void AfterDelete(Map<Id, SObject> oldItems) {
       // ACFS_FormulaShare_Service.processFormulaShare();   
    }
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {
       // ACFS_FormulaShare_Service.processFormulaShare();   
    }
}