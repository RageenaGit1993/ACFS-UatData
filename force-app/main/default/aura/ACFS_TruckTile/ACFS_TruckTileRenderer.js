({
	handleDestroy : function(component, event, helper) {
        console.log('clear interval due to navigation');
        window.clearInterval(component.get("v.setIntervalId"));
    },
})