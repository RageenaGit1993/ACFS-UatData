/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-10-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-02-2021   TQDev   Initial Version
**/
public class ACFS_ContainerTriggerHandler implements ITriggerHandler
{
    // Allows unit tests (or other code) to disable this trigger for the transaction
    public static Boolean TriggerDisabled = false;
 
    /*
        Checks to see if the trigger has been disabled either by custom setting or by running code
    */
    public Boolean IsDisabled()
    {        
        if(!TriggerSettings__c.getInstance().Container_Trigger_Disabled__c) {
            return TriggerDisabled;
        }else{
            return True;
        }
        
    }
 
    public void BeforeInsert(List<SObject> newItems) {
        ACFS_ContainerService.createComtracIdForContainer(newItems);
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems,null);
        if(Label.PUBLISH_TRUCKMATE_EVENT == 'YES'){
            ACFS_ContainerService.populateShippingLine(newItems , null);
        }
        //AP-1164
        //ACFS_ContainerService.calculateDehireForContainer(newItems, null);
    }
 
    public void BeforeUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) { 
        ACFS_ContainerService.updateContainerJourneyTime(newItems,oldItems);               
        ACFS_TimeZoneConversionService.updateTimeStampFields(newItems.values(),oldItems);
        //AP-1164
        ACFS_ContainerService.calculateDatesForContainer(newItems.values(),oldItems);
        if(Label.PUBLISH_TRUCKMATE_EVENT == 'YES'){
            Map<Id,ACFS_Container__c> oldMap = (Map<Id,ACFS_Container__c>) oldItems;
            ACFS_ContainerService.populateShippingLine(newItems.values() , oldMap);
        }
        
    } 
 
    public void BeforeDelete(Map<Id, SObject> oldItems) {}
 
    public void AfterInsert(Map<Id, SObject> newItems) {               
        ACFS_ContainerService.processAndCreateCESForContainer(newItems);
        ACFS_FormulaShare_Service.processFormulaShare();
        ACFS_ContainerService.updateOrderRollupFields(newItems,new Map<Id,Sobject>());
    
    }
 
    public void AfterUpdate(Map<Id, SObject> newItems, Map<Id, SObject> oldItems) {
        ACFS_ContainerService.updateContainerEventSummaryTimezone(newItems, oldItems);
        ACFS_ContainerService.updateOrderRollupFields(newItems,oldItems);
        ACFS_ContainerService.extractNotificationContainers(newItems,oldItems); 
        //This is diabled as it is causing cpu timeout exceptions   ACFS_FormulaShare_Service.processFormulaShare();
    }
    
    public void AfterDelete(Map<Id, SObject> oldItems) {
       ACFS_FormulaShare_Service.processFormulaShare();   
       ACFS_ContainerService.updateOrderRollupFields(new Map<Id,Sobject>(),oldItems);
    }
    
    public void AfterUndelete(Map<Id, SObject> oldItems) {
       ACFS_FormulaShare_Service.processFormulaShare();   
    }
}