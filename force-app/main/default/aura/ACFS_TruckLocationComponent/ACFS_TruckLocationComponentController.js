({  
    doInit: function(component, event, helper) {  
        helper.getDeliveryLocations(component, event);
		helper.pollApex(component, event, helper);
    },
    handleDeliveryLocationChange: function(component, event, helper) {
        var selectedPicklistValue= component.find("deliveryPickList").get("v.value");        
        component.set("v.selectedDeliveryLocation",selectedPicklistValue);       
		 helper.fetchAddr(component, event, helper);
 
    },      
	handleDestroy : function(component, event, helper) {
        console.log('clear interval due to navigation');
        window.clearInterval(component.get("v.setIntervalId"));
    }, 
    handleOpenModal: function(component, event, helper) {
        //For Display Modal, Set the "openModal" attribute to "true"
        var ctarget = event.currentTarget;
        var id_str = ctarget.dataset.value;
        component.set("v.selectedContainerId", id_str);
        component.set("v.openModal", true);
    },
     
    handleCloseModal: function(component, event, helper) {
        //For Close Modal, Set the "openModal" attribute to "fasle"  
        component.set("v.openModal", false);
    }      
})