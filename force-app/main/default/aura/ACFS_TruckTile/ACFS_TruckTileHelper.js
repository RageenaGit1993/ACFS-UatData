({
        fetchAddr : function(component, event, helper) {  

          
        var action = component.get("c.fetchAddresses"); 
        action.setParams({
            containerId: component.get("v.containerId") 
        });
        action.setCallback(this, function(response) {      	           
           
            console.log(component.get("v.containerId"));
            var state = response.getState();  
            console.log('state'+state);
            if ( state === "SUCCESS" ) {                    
                component.set( "v.markers", response.getReturnValue().listAddrWrap );  
                component.set('v.zoomLevel', 4);
 				component.set( "v.center", response.getReturnValue().center );
               // console.log('trucktile'+JSON.stringify((response.getReturnValue().listAddrWrap)));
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