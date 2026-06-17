({
    openModel: function(component, event, helper) {
       // Set isModalOpen attribute to true
       component.set("v.isModalOpen", true);

        var invokeFlow = component.find("flowRenderer");

        var parameters = "v.parameters"+event.getSource().getLocalId();
        var flow = "v.flowId"+event.getSource().getLocalId();;

        var flowInputVariablesString = component.get(parameters);

        if(!$A.util.isEmpty(flowInputVariablesString))
        {
            try{
                var flowInputVariables = JSON.parse(flowInputVariablesString);
                var searchMask = "_recordid_";
                var regEx = new RegExp(searchMask, "ig");
                var replaceMask = component.get("v.recordId");

                if(replaceMask != null && replaceMask != undefined && !$A.util.isEmpty(replaceMask))
                {
                    for(var i=0;i<flowInputVariables.length;i++)
                    {
                        flowInputVariables[i].value = flowInputVariables[i].value.replace(regEx, replaceMask);
                    }
                }
                component.set("v.flowInputVariables",flowInputVariables);
            }catch(err){
                helper.showToast(component,'error','ERROR',err+'', 'dismiss');
                return;
            }
        }        
        //Reference flow's Unique Name
        invokeFlow.startFlow(component.get(flow), flowInputVariables);
    },
   
    closeModel: function(component, event, helper) {
       // Set isModalOpen attribute to false  
       component.set("v.isModalOpen", false);
    },
   
    submitDetails: function(component, event, helper) {
       // Set isModalOpen attribute to false
       //Add your code to call apex method or do some processing
       component.set("v.isModalOpen", false);
    },
    handleStatusChange : function (component, event) {
        if(event.getParam("status") === "FINISHED") {
            component.set("v.isModalOpen", false);
            $A.get('e.force:refreshView').fire();
            component.find("overlayLib").notifyClose();
        }
    }
 })