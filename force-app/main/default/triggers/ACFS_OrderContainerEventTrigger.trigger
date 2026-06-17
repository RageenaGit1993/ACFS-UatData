trigger ACFS_OrderContainerEventTrigger on ACFS_Order_ContainerEvent__e (after insert) {
	if (Trigger.IsAfter)
        {
            if (Trigger.IsInsert){
            	ACFS_OrderContainerEventService.processContainerPlatformEvents(Trigger.newMap);	    
            }
        }
}