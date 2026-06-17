({
    getDataHelper : function(component, event) {
        var action = component.get("c.getRecords");
        //Set the Object parameters and Field Set name
        action.setParams({
            recId: component.get( "v.recordId" ),  
            parentFldNam: component.get( "v.parentFieldName" ),  
            strObjectName : component.get("v.objectInfo"),
            strFieldSetName :  component.get("v.fieldSetName"),
            pageSize : component.get("v.pageSize").toString(),
            pageNumber : component.get("v.pageNumber").toString(),
            whereClause: component.get("v.whereClause").toString()
            
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if(state === 'SUCCESS'){
                
                var columns = response.getReturnValue().lstDataTableColumns;
             
                component.set("v.mycolumns", columns);
                component.set("v.mydata", response.getReturnValue().lstDataTableData);    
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
            recId: component.get( "v.recordId" ),  
            parentFldNam: component.get( "v.parentFieldName" ), 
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
    
    sendRecordForPlanning: function(component, event, selectedRecords,planningStatus,
                                   wharfReqDate,planningReference) { 
        this.toggle(component, event);
        
        //call apex class method
        var action = component.get('c.sendRecordsForPlanning');
        // pass the all selected record's Id's to apex method 
        action.setParams({
            "containerList": selectedRecords,
            "planningStatus":planningStatus,
            "wharfRequiredDate":wharfReqDate,
            "planningReference":planningReference            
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
                    
                    this.openModel(component, event,this, msg,'success',false); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error',false); 
                }  
                // call the onLoad function for refresh the List view  
                $A.get('e.force:refreshView').fire();
                //this.getDataHelper(component, event);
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
                    
                    this.openModel(component, event,this, msg,'success',false); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error',false); 
                }  
                // call the onLoad function for refresh the List view  
                $A.get('e.force:refreshView').fire();
                //this.getDataHelper(component, event);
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
                    
                    this.openModel(component, event,this, msg,'success',false); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error',false); 
                }  
                // call the onLoad function for refresh the List view  
                $A.get('e.force:refreshView').fire();
                //this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    },
    
     cancelPlanning: function(component, event, selectedRecords) { 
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
                var msg = "Status for selected records was set to [Not Booked] successfully ."; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success',false); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error',false); 
                }  
                // call the onLoad function for refresh the List view  
                $A.get('e.force:refreshView').fire();
                //this.getDataHelper(component, event);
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
    
    
    openModel: function(component, event, helper,msg,action,displayInput) {
        // Set isModalOpen attribute to true
        component.set("v.modalMessage",msg);
        component.set("v.isModalOpen", true);
        component.set("v.modalAction", action);
        component.set("v.displayInputValues", displayInput);
        
    },
                    
   saveContainerRecords: function(component, event, selectedRecords) { 
        this.toggle(component, event);
        //call apex class method
        var action = component.get('c.saveContainerRecords');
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
                var msg = "The records have been updated successfully"; 
                if (!$A.util.isUndefinedOrNull(result)) {
                    
                    this.openModel(component, event,this, msg,'success',false); 
                }
                else{
                    msg = "Error Updating Records ,Please Try again"; 
                    this.openModel(component, event,this, msg,'error',false); 
                }  
                // call the onLoad function for refresh the List view  
                $A.get('e.force:refreshView').fire();
                //this.getDataHelper(component, event);
            }
        });
        $A.enqueueAction(action);
    }, 
     sortData: function (component, fieldName, sortDirection) {
        var fname = fieldName;
        var data = component.get("v.mydata");
        var reverse = sortDirection !== 'asc';
        data.sort(this.sortByfield(fieldName, reverse))
        component.set("v.mydata", data);
    },
    
    sortByfield: function (field, reverse) {
        var key = function(x) {return x[field]};
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    },
    
    convertListToCSV : function(component, sObjectList){
        if (sObjectList == null || sObjectList.length == 0) {
            return null; // 
        }
        // CSV file parameters.
        var columnEnd = ',';
        var lineEnd =  '\n';
        
        let colList = component.get("v.mycolumns");
        var keysHeader = new Set();
        keysHeader.add('Id');
        colList.forEach(function (header) {
            keysHeader.add(header.label)
        });

        // Get the CSV header from the list.
        var keys = new Set();
        sObjectList.forEach(function (record) {
            Object.keys(record).forEach(function (key) {
                keys.add(key);
            });
        });

        // 
        keys = Array.from(keys);
        keysHeader = Array.from(keysHeader);
        
        var csvString = '';
        csvString += keysHeader.join(columnEnd);
        csvString += lineEnd;

        for(var i=0; i < sObjectList.length; i++){
            var counter = 0;

            for(var sTempkey in keys) {
                var skey = keys[sTempkey] ;

                // add , after every value except the first.
                if(counter > 0){
                    csvString += columnEnd;
                }

                // If the column is undefined, leave it as blank in the CSV file.
                var value = sObjectList[i][skey] === undefined ? '' : sObjectList[i][skey];
                csvString += '"'+ value +'"';
                counter++;
            }

            csvString += lineEnd;
        }

        return csvString;
    },
})