({
    doInit : function(component, event, helper) {	
         component.set("v.defaultRows", []);
        helper.getDataHelper(component, event);
        helper.getTotalCount(component, event);
        
    },
    
     onFirst: function(component, event, helper) {
        var totalPages = component.get("v.totalPages");
        component.set("v.isLastPage", false);
        component.set("v.pageNumber", 1);
        helper.getDataHelper(component, event);     
    },
    onPrev: function(component, event, helper) {
        var pageNumber = component.get("v.pageNumber");
        var totalPages = component.get("v.totalPages");
        if(pageNumber <= totalPages){
            component.set("v.isLastPage", false);
            component.set("v.pageNumber", pageNumber-1);
            helper.getDataHelper(component, event);     
        } 
    },
    onNext: function(component, event, helper) {
        var pageNumber = component.get("v.pageNumber");
        var totalPages = component.get("v.totalPages");
        if(totalPages > pageNumber){
            component.set("v.pageNumber", pageNumber+1);
            helper.getDataHelper(component, event);
            if(pageNumber==(totalPages-1)){
                component.set("v.isLastPage", true); 
            }
        }
    },
    onLast: function(component, event, helper) {
        var lastPage = component.get("v.totalPages");
        component.set("v.isLastPage", true); 
        component.set("v.pageNumber", lastPage);
        helper.getDataHelper(component, event);
    },
    
    //For Delete selected records 
    sendForPlanning: function(component, event, helper) {
        let message= 'Selected Records will be moved to Planning tab. Please click Ok to confirm';
        let action = 'sendforplanning';        
        helper.openModel(component, event, helper,message,action);      
    },
     //For Delete selected records 
    requestDelivery: function(component, event, helper) {
        let message= 'Delivery Request will be processed for selected records. Please click Ok to confirm';
        let action = 'requestdelivery';        
        helper.openModel(component, event, helper,message,action);      
    }, 
      //For Delete selected records 
    scheduleCollection: function(component, event, helper) {
        let message= 'Collection Request will be processed for selected records. Please click OK to confirm';
        let action = 'schedulecollection';        
        helper.openModel(component, event, helper,message,action);      
    },
    warehouseCollection: function(component, event, helper) {
      let message= 'Unpack/ pack date has been requested for the selected records. Please click OK to confirm';
      let action = 'warehouseCollection';        
      helper.openModel(component, event, helper,message,action);      
    },
      //For cancelling selected records 
    cancelDelivery: function(component, event, helper) {
        let message= 'Delivery Request will be cancelled for selected records. Please click OK to confirm';
        let action = 'canceldelivery';        
        helper.openModel(component, event, helper,message,action);      
    },    
    
    updateSelectedRows: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        component.set('v.selectedRows', selectedRows);
    },
    
   closeModel: function(component, event, helper) {
      // Set isModalOpen attribute to false  
      component.set("v.modalMessage",'');
      component.set("v.isModalOpen", false);
        component.set("v.modalAction", '');  
   },
  
   submitDetails: function(component, event, helper) {
      // Set isModalOpen attribute to false
      //Add your code to call apex method or do some processing
      component.set("v.modalMessage",'');
      component.set("v.isModalOpen", false);
      
       let action = component.get("v.modalAction");  
        console.log("action"+JSON.stringify(action)); 
       if(action === 'sendforplanning'){
       	  var selectedRecords = component.get("v.selectedRows");
          console.log("sendForPlanning"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.sendRecordForPlanning(component, event, selectedRecords);    
       }
       
       if(action === 'requestdelivery'){
       	  var selectedRecords = component.get("v.selectedRows");
          console.log("requestdelivery"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.requestForDelivery(component, event, selectedRecords);    
       }

	 
       if(action==='schedulecollection'){
        console.log("warehouseCollection $$$$$$$$$$$$$$$$$");
          var selectedRecords = component.get("v.selectedRows");
          console.log("requestdelivery"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.requestCollection(component, event, selectedRecords);     
       }  

       if(action === 'warehouseCollection'){
        console.log("warehouseCollection $$$$$$$$-----------$$$$$$$$$");
        var selectedRecords = component.get("v.selectedRows");
        console.log("warehouse collection "+JSON.stringify(selectedRecords));  
      // call the helper function and pass all selected record id's.    
       helper.requestForUnpack(component, event, selectedRecords);     
     }  
       
       if(action==='canceldelivery'){
          var selectedRecords = component.get("v.selectedRows");
          console.log("canceldelivery"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.cancelDelivery(component, event, selectedRecords);     
       }        
       
       
		component.set("v.modalAction", '');  
   },  
    
   
    handleSaveContainers: function(component, event, helper) {
             var draftValues = event.getParam('draftValues');
          console.log("draftValues"+JSON.stringify(draftValues));
        helper.saveContainerRecords(component, event, draftValues);    
    }   

 
})