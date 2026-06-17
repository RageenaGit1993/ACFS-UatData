/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 12-01-2020
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   12-01-2020   ChangeMeIn@UserSettingsUnder.SFDoc   Initial Version
**/
public class ACFS_AccountRelationshipTriggerHandler implements ITriggerHandler{
	// Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {        
        if(!TriggerSettings__c.getInstance().AccountRelationship_Trigger_Disabled__c) {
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
        ACFS_FormulaShare_Service.processFormulaShare();             
    }
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        ACFS_FormulaShare_Service.processFormulaShare();
    }
   
    public void AfterDelete(Map<Id, SObject> oldItems) {
       // ACFS_FormulaShare_Service.processFormulaShare();   
    }
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {
      //  ACFS_FormulaShare_Service.processFormulaShare();   
    }
}