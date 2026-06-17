trigger ACFS_AccountRelationshipTrigger on AccountRelationship (before insert, after insert,before update, after update, after delete, before delete) {
	TriggerDispatcher.Run(new ACFS_AccountRelationshipTriggerHandler());
}