({
    getDataHelper : function(component, event) {
        var action = component.get("c.getRecords");
        //Set the Object parameters and Field Set name
        action.setParams({
            strObjectName : component.get("v.objectInfo"),
            strFieldSetName :  component.get("v.fieldSetName"),
            pageSize : component.get("v.pageSize").toString(),
            pageNumber : component.get("v.pageNumber").toString(),
            whereClause: component.get("v.whereClause").toString()
            
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === 'SUCCESS'){
                
                let urlLink ;
                var siteIndex = window.location.href.indexOf(/s/);
                var sObjectName = component.get("v.objectInfo");
                var rows = response.getReturnValue().lstDataTableData;
                console.log('urlLink --> '+window.location.href);
                console.log('strObjectName --> '+sObjectName);

                if( siteIndex > 0){
                    urlLink = window.location.href.split('/s/')[0];
                }else{

                }
               
                for ( var i = 0; i < rows.length; i++ ) {
                   
                    var row = rows[i];
                    if ( row.Warehouse__r ) {
                        row.Warehouse__c = row.Warehouse__r.Name;
                        console.log('rowData --> '+JSON.stringify(row.Warehouse__r.Name));
                    }

                    if(sObjectName == 'ACFS_Container__c') {
                        //row.linkName = urlLink+'/s/acfs-container/'+row.Id;
                        row.linkName = siteIndex > 0 ? urlLink+'/s/acfs-container/'+row.Id : '/'+row.Id;
                        console.log('row Link --> '+row.linkName);                    
                    }
                }                

                var columns = response.getReturnValue().lstDataTableColumns;
             
                //Find index of specific object using findIndex method.    
                let objDtIndex = columns.findIndex((obj => obj.fieldName == 'Freight_AV_Forecast__c'));
                if (!$A.util.isUndefinedOrNull(objDtIndex) && objDtIndex>0) {
                columns[objDtIndex].type = 'date', 
                columns[objDtIndex].typeAttributes = {
                                    day: 'numeric',
                                    month: 'numeric',
                                    year: 'numeric',
                                    hour: '2-digit',
                                    minute: '2-digit',
                                    hour12: true
                                    }
                }

                let objNameIndex = columns.findIndex((obj => obj.fieldName == 'Name'));
                if (objNameIndex != -1 && sObjectName == 'ACFS_Container__c') {
                    columns[objNameIndex].fieldName = 'linkName';
                    columns[objNameIndex].type = 'url';
                    columns[objNameIndex].typeAttributes = { label: { fieldName: 'Name' },target: '_self'};
                }

                let objIndex = columns.findIndex((obj => obj.fieldName == 'Required_Date__c'));
                if (!$A.util.isUndefinedOrNull(objIndex) && objIndex>0) {
                //Update object's name property.
                //columns[objIndex].typeAttributes = {month: "2-digit",day: "2-digit",year: "numeric"}
                columns[objIndex].type = 'date-local'
                }
 
				let objIndexdl = columns.findIndex((obj => obj.fieldName == 'Delivery_Availability_Community__c'));
                if (!$A.util.isUndefinedOrNull(objIndexdl) && objIndexdl>0) {
                //Update object's name property.
                //columns[objIndex].typeAttributes = {month: "2-digit",day: "2-digit",year: "numeric"}
                columns[objIndexdl].cellAttributes ={ class: { fieldName: 'Delivery_Availability_Community__c' } };
                }

                let objIndexwh = columns.findIndex((obj => obj.fieldName == 'Warehouse__r.Name'));
                if (!$A.util.isUndefinedOrNull(objIndexwh) && objIndexwh>0) {
                    //Update object's name property.                
                    columns[objIndexwh].fieldName = 'Warehouse__c';
                }

                console.log('Data --> '+JSON.stringify(rows));
                  console.log('Column --> '+JSON.stringify(columns)) 
                  //console.log('Data --> '+JSON.stringify(response.getReturnValue().lstDataTableData))   
                
                component.set("v.mycolumns", columns);
                component.set("v.mydata", rows);    
            }else if (state === 'ERROR'){
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }else{
                console.log('Something went wrong, Please check with your admin');
            }
        });
        $A.enqueueAction(action);	
    },
    
    getTotalCount: function(component, helper) {
        const action = component.get("c.getTotalCount");
        action.setParams({
            strObjectName : component.get("v.objectInfo"),
            whereClause: component.get("v.whereClause").toString()
            
        });
        // Register the callback function
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === 'SUCCESS'){
                var result = response.getReturnValue();
                var pageSize=component.get("v.pageSize");
                component.set("v.totalRecords", result)
                var totalPages = Math.ceil(result/pageSize);
                component.set("v.totalPages",totalPages);
            }
        });
        $A.enqueueAction(action);
    },
    
    sendRecordForPlanning: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.sendRecordsForPlanning');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = "The records have been sent successfully for planning."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
    requestForDelivery: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.requestForDelivery');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = "Delivery Request placed for selected records."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },
                    
     requestCollection: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.requestCollection');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = "Collection Request placed for selected records."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },

    requestForUnpack: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.requestForUnpack');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = "Collection Request placed for selected records."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
     cancelDelivery: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.requestCancellation');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = "Delivery Request cancelled for selected records."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
    showToast : function(component, event, message, msg_mode) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "message": message,
            "duration":' 5000',
            "type": msg_mode,
            "mode": 'dismissible'
        });
        toastEvent.fire();
    },
    
    toggle: function (component, event) {
        var spinner = component.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
    
    openModel: function(component, event, helper,msg,action) {
        // Set isModalOpen attribute to true
        component.set("v.modalMessage",msg);
        component.set("v.isModalOpen", true);
        component.set("v.modalAction", action);  
    },
                    
   saveContainerRecords: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.saveContainerRecords');
        var eventSrc = component.get("v.displayScheduleCollection") ? 'Collection' : (component.get("v.displayRequestDelivery") ? 'Delivery' : '');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords,
            "eventSrc": eventSrc
        });
        action.setCallback(this, function(response) {
            //store state of response
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(state);
                console.log(response.getReturnValue());
                var result = response.getReturnValue(); 
                this.toggle(component, event);
                var msg = eventSrc + " Request updated for selected records."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success'); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error'); 
                }  
                // call the onLoad function for refresh the List view  
                //$A.get('e.force:refreshView').fire();
                this.getDataHelper(component, event);
            } else if ( state === "ERROR" ) {  
               
                this.toggle(component, event);
 				var errors = action.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                       //alert( errors[0].message );  
                       this.openModel(component, event,this, errors[0].message,'error'); 
                    }
                } 
            } 
        });
        $A.enqueueAction(action);
    }, 
    
})