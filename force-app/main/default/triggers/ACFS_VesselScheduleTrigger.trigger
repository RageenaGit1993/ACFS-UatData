/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-19-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   02-19-2021   TQDev   Initial Version
**/
trigger ACFS_VesselScheduleTrigger on Vessel_Schedule__c (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_VesselScheduleTriggerHandler());
}