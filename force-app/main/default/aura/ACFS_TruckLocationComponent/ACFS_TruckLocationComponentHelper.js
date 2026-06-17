({
  getDeliveryLocations: function(component, event) {
        var action = component.get("c.getLocations");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                var fieldMap = [];
                for(var key in result){
                    fieldMap.push({key: key, value: result[key]});
                }
                component.set("v.fieldMap", fieldMap);
            }
        });
        $A.enqueueAction(action);
    },
    
        fetchAddr : function(component, event, helper) {  
          
        var action = component.get("c.fetchAddresses"); 
        action.setParams({
            location: component.get("v.selectedDeliveryLocation") 
        });
        action.setCallback(this, function(response) {      	           
           
            //console.log(component.get("v.selectedDeliveryLocation"));
            var state = response.getState();  

            if ( state === "SUCCESS" ) {                    
                 component.set( "v.listOfAddress", response.getReturnValue().listOfAddress ); 
            }  
              
        });  
        $A.enqueueAction( action );  
          
    },     
    pollApex : function(component, event, helper) { 	
        helper.fetchAddr(component, event, helper);

        window.clearInterval(component.get("v.setIntervalId"));
        
        var deplayMs = $A.get("$Label.c.DL_MAP_DELAY");

         var interval =  window.setInterval(
            $A.getCallback(function() {
				helper.fetchAddr(component, event, helper);
            }), deplayMs
        );        
        component.set("v.setIntervalId", interval) ;      
    },

})