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
        let message= 'Selected Records will be moved to Planning tab,Please click Ok to confirm';
        let action = 'sendforplanning';        
        helper.openModel(component, event, helper,message,action,true);    
         
    },
     //For Delete selected records 
    requestDelivery: function(component, event, helper) {
        let message= 'Delivery Request will be processed for selected records,Please click Ok to confirm';
        let action = 'requestdelivery';        
        helper.openModel(component, event, helper,message,action,false);      
    }, 
      //For Delete selected records 
    scheduleCollection: function(component, event, helper) {
        let message= 'Collection Request will be processed for selected records,Please click OK to confirm';
        let action = 'schedulecollection';        
        helper.openModel(component, event, helper,message,action,false);      
    },
      //For cancelling selected records 
    cancelPlanning: function(component, event, helper) {
        let message= 'Selected containrs will be sent back to [Not Booked] Status,Please click OK to confirm';
        let action = 'cancelplanning';        
        helper.openModel(component, event, helper,message,action,false);      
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
           console.log(component.find('select').get('v.value') + ' -planning status');
            console.log(component.find('wharfreqdate').get('v.value') + ' -wharfrequireddate.');
            console.log(component.find('planningreference').get('v.value') + ' -planning reference.');

		let planningStatus = component.find('select').get('v.value');
        let wharfReqDate = component.find('wharfreqdate').get('v.value');
        let planningReference = component.find('planningreference').get('v.value');
           // call the helper function and pass all selected record id's.    
         helper.sendRecordForPlanning(component, event, selectedRecords,planningStatus,wharfReqDate,planningReference);    
       }
       
       if(action === 'requestdelivery'){
       	  var selectedRecords = component.get("v.selectedRows");
          console.log("requestdelivery"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.requestForDelivery(component, event, selectedRecords);    
       }

	 
       if(action==='schedulecollection'){
          var selectedRecords = component.get("v.selectedRows");
          console.log("requestdelivery"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.requestCollection(component, event, selectedRecords);     
       }  
       
       if(action==='cancelplanning'){
          var selectedRecords = component.get("v.selectedRows");
          console.log("cancelplanning"+JSON.stringify(selectedRecords));  
        // call the helper function and pass all selected record id's.    
         helper.cancelPlanning(component, event, selectedRecords);     
       }        
       
       
		component.set("v.modalAction", '');  
   },  
    
   
    handleSaveContainers: function(component, event, helper) {
             var draftValues = event.getParam('draftValues');
          console.log("draftValues"+JSON.stringify(draftValues));
        helper.saveContainerRecords(component, event, draftValues);    
    },
    
    sortColumn : function (component, event, helper) {
        var fieldName = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection');
        component.set("v.sortedBy", fieldName);
        component.set("v.sortedDirection", sortDirection);
        helper.sortData(component, fieldName, sortDirection);
    },
   
    downloadCsv : function(component, event, helper){
        var recordsList = component.get("v.mydata");

        // call the helper function which returns the CSV data as a String
        var csv = helper.convertListToCSV(component, recordsList);

        if (csv == null){return;}

        // Create a temporal <a> html tag to download the CSV file
        var hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csv);
        hiddenElement.target = '_self';
        hiddenElement.download = component.get("v.fileName");
        document.body.appendChild(hiddenElement); //Required for FireFox browser
        hiddenElement.click(); // using click() js function to download csv file
    },

 
})