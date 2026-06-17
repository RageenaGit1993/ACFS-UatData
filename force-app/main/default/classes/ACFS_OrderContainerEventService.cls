/**
* @description       : Update Container Event Summary record with the event date/time, 
Movemement details, container location.
* @author            : TQDev
* @TestClass: ACFS_OrderContainerEventServiceTest
* @group             : 
* @last modified on  : 03-09-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                            Modification
* 1.0   11-16-2020   TQDev                             Initial Version
* 2.0   12-07-2020   TQDev                             Modification to include movement code for container location
* 3.0   02-17-2021   TQDev                             Timezone event date time text field
* 4.0   02-25-2021   TQDev                             Maximas unique identifier modification to Container Key
* 5.0   03-09-2021   TQDev                             Multiple events for same container modifications
* 6.0	08-06-2022	 TQDev							   updateContainerRecords method.
* 7.0   06-07-2022   TQDev							   update updatePlatformEventDetails method for Branch Code and Job Type
**/
public class ACFS_OrderContainerEventService {
    
    
    private static List<String> allEventCodes = new List<String>();
    private static List<String> allMovementCodes = new List<String>();
    private static List<String> allContainerNos = new List<String>();
    
    private static List<String> comtracRefIds = new List<String>();
    private static List<String> containerNos = new List<String>();
    private static List<String> orderReference = new List<String>();
    private static List<String> customerCode = new List<String>();
    private static List<String> containerKeys = new List<String>();
    
    private static Map<String, ACFS_EventCode_FieldMapping__mdt> mapEventCodeFields = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
    private static Map<String, ACFS_EventCode_FieldMapping__mdt> mapEventCodeContainerLocation = new Map<String,ACFS_EventCode_FieldMapping__mdt>();
    private static Map<String, ACFS_EventCode_FieldMapping__mdt> mapRailEvtCodeMDT = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
    private static Map<String, ACFS_Container_Event_Summary__c> mapContainerEventSummary = new Map<String, ACFS_Container_Event_Summary__c>();
    private static Map<Id, ACFS_Order_ContainerEvent__e> mapContainerPlatformEvents = new Map<Id, ACFS_Order_ContainerEvent__e>();
    private static Map<Id, String> mapCESUniqueIdentifier = new Map<Id,String>();
    private static Map<ACFS_Order_ContainerEvent__e, String> mapAllExceptions = new Map<ACFS_Order_ContainerEvent__e, String>();
    private static List<Exception_Log__c> listOfExceptions = new List<Exception_Log__c>();
    
    private static Map<Id,ACFS_Container_Event_Summary__c> mapCESToUpdateById = new Map<Id,ACFS_Container_Event_Summary__c>();
    private static Map<Id, Preorder__c> mapPreOrderToUpdate = new Map<Id, Preorder__c>();
    private static Map<Id, Staging_Container__c> mapStagingToUpdate = new Map<Id, Staging_Container__c>();
    private static Map<Id, ACFS_Container__c> mapContainerToUpdate = new Map<Id, ACFS_Container__c>();
    
    private static Map<Id, ACFS_Order_ContainerEvent__e> mapPreOrder = new Map<Id, ACFS_Order_ContainerEvent__e>();
    private static Map<Id, ACFS_Order_ContainerEvent__e> mapStaging = new Map<Id, ACFS_Order_ContainerEvent__e>();
    private static Map<Id, ACFS_Order_ContainerEvent__e> mapContainer = new Map<Id, ACFS_Order_ContainerEvent__e>();
    
    private static List<String> ccStatusList = new List<String>{'Closed','Cancelled'};
    private static Map<String,String> keyEventMap;
    private static List<String> railEventCodes = new List<String>();
    
    static{
        keyEventMap = new Map<String,String>();
        for(String keyValue: Label.ACFS_KEY_CONTAINER_EVENT_LIST.split(',')){
            String[] keayValuePair = keyValue.split('='); 
            keyEventMap.put(keayValuePair[0],keayValuePair[1]);
        }
        
        railEventCodes = Label.RAIL_EVENT_CODES.split(',');
    }

        
        /**
* @description : Process Trigger.newMap
* @author :TQDev | 11-26-2020 
* @param : newPEItems - Trigger.newMap 
**/
        public static void processContainerPlatformEvents(Map<Id,SObject> newPEItems){
            try{
                mapContainerPlatformEvents = (Map<Id, ACFS_Order_ContainerEvent__e>) newPEItems; 
                // get all event codes, container number from platform event
                for(Id key : mapContainerPlatformEvents.keySet()){
                    if(mapContainerPlatformEvents.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP ||
                       mapContainerPlatformEvents.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS){
                           allEventCodes.add(mapContainerPlatformEvents.get(key).Event_Code__c );
                       }
                    if(mapContainerPlatformEvents.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP &&
                       String.isNotBlank(mapContainerPlatformEvents.get(key).Comtrac_Ref_Id__c)){
                           comtracRefIds.add(mapContainerPlatformEvents.get(key).Comtrac_Ref_Id__c);
                       }
                    if(mapContainerPlatformEvents.get(key).Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS &&
                       String.isNotBlank(mapContainerPlatformEvents.get(key).Container_Key__c)){
                           containerKeys.add(mapContainerPlatformEvents.get(key).Container_Key__c);      
                       }
                }
				
				System.debug('-----> Event Codes' + allEventCodes);
                if(allEventCodes.size()>0){
                    // get map<EventCode,ACFS_EventCode_FieldMapping__mdtt>
                    prepareEventCodeMapping();
                    //System.debug('----->Event Code map' + mapEventCodeFields);
                    // get map<EventCode+MovementCode,ACFS_Container_Location_CMT__mdt>
                    System.debug('----->EventMovement Container Location map' + mapEventCodeContainerLocation);
                    mapContainerEventSummary = getContainerSummaryMapping();
                    checkAvailabilityAndUpdate();
                }
				
		  }catch(Exception ex) {
                System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                UTIL_Logging.logException(exLog);
            }
        }
		
	
    
    /**
* @description : Get event code DateTime Field API, Movement Code Field API from custom metadata
* @author : TQDev | 11-26-2020 
* @param 
**/
    public static void prepareEventCodeMapping(){
        Map<String, ACFS_EventCode_FieldMapping__mdt> eventFieldMappings = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
        Map<String, ACFS_EventCode_FieldMapping__mdt> containerLocationMappings = new Map<String, ACFS_EventCode_FieldMapping__mdt>();
		// get map<EventCode,Custom Metadata object>   
        for(ACFS_EventCode_FieldMapping__mdt eventRec :[SELECT Id,DeveloperName,DateTime_Field_API_Name__c, Event_Code__c, 
															   Event_Description__c, Movement_Field_API_Name__c, 
															   Active__c, Source__c, Job_Type__c, Movement_Code__c, 
															   Movement_Code_Description__c, Current_Location__c, 
															   Container_Status__c, Key_Container_Events__c, 
															   Truck_ETA_Calc_Reference__c, Event_Code_Field_API_Name__c,
                                                        	   Container_Location_Category__c, Customs_ICS_Calc_Reference__c,
                                                        	   Pickup_From__c, Deliver_To__c, Container_KeyDateField_API__c, Branch_Code__c   
															   FROM ACFS_EventCode_FieldMapping__mdt
															   WHERE Event_Code__c IN :allEventCodes and Active__c=true])
        {
            eventFieldMappings.put(eventRec.Event_Code__c , eventRec);
			containerLocationMappings.put(eventRec.Event_Code__c + eventRec.Movement_Code__c , eventRec);
            if(railEventCodes.contains(eventRec.Event_Code__c)){
                mapRailEvtCodeMDT.put(eventRec.Event_Code__c + eventRec.Job_Type__c + eventRec.Branch_Code__c, eventRec);
            }
        }        
        mapEventCodeFields = eventFieldMappings;
		mapEventCodeContainerLocation = containerLocationMappings;
    }    

    
    /**
* @description : Get 1Stop Container Event Summary records based on Comtrac_Ref_Id
*                Get Maximas Container Event Summary records based on (Customer Code + Order Ref Number + Container Number)
* @author : TQDev | 11-26-2020 
* @param 
**/
    public static Map<String, ACFS_Container_Event_Summary__c> getContainerSummaryMapping(){
        Map<String, ACFS_Container_Event_Summary__c> containerEventRecs = new Map<String, ACFS_Container_Event_Summary__c>();
        
        String query = '';        
        query += ' SELECT '+ACFS_Utilities.getAllFields('ACFS_Container_Event_Summary__c');
        query += ' FROM ACFS_Container_Event_Summary__c ';
        
        //get map<ComtracRef Id,Container event summary object> for 1Stop
        if(comtracRefIds.size() > 0){
            String queryBycomtrac = '';
            queryBycomtrac = query + ' WHERE Comtrac_Ref_Id__c IN : comtracRefIds ';
            List<ACFS_Container_Event_Summary__c> CESByComtracId = database.query(queryBycomtrac);
            If(CESByComtracId.size()>0){
                for(ACFS_Container_Event_Summary__c summaryRec : CESByComtracId ){
                    containerEventRecs.put(summaryRec.Comtrac_Ref_Id__c, summaryRec);
                }
            }
            
        }
        
        // get map<ContainerKey ,Container Number,Container event summary object> for Maximas        
        if(containerKeys.size() > 0){
            String queryBycontainerKey = '';
            queryBycontainerKey = query + ' WHERE Container_Key__c IN :containerKeys ';
            List<ACFS_Container_Event_Summary__c> CESByContainerNo = database.query(queryBycontainerKey);
            If(CESByContainerNo.size()>0){
                for(ACFS_Container_Event_Summary__c summaryRec : CESByContainerNo ){
                    containerEventRecs.put(summaryRec.Container_Key__c, summaryRec);
                }
            }      
        }     
        System.debug('---->ContainerEventRecs :' + containerEventRecs);
        return containerEventRecs;
    }
	
    /**
* @description : Update Container Event Summary Event DateTime & Movement Code for all incoming platform events
*             Create Exception Log if Event Code mapping is missing in Custom metadata
*             Create Exception Log if Container Event Summary record is missing
*             For event code IMPORT PREADVICE , get the PreOrder,Staging,Container collection
* @author : TQDev | 11-26-2020 
* @param 
**/
    public static void checkAvailabilityAndUpdate(){
        System.debug('------ Map Platform Events: ' +mapContainerPlatformEvents );

        for(Id eventRecId : mapContainerPlatformEvents.keySet()){
            
            
            ACFS_Order_ContainerEvent__e tempOrderPE = new ACFS_Order_ContainerEvent__e();
            tempOrderPE = mapContainerPlatformEvents.get(eventRecId);
            System.debug('@ Map contains code '+mapEventCodeFields.containsKey(tempOrderPE.Event_Code__c));
            //Check if event code is present in custom metadata map
            //if not present add to exception list
            if(!mapEventCodeFields.containsKey(tempOrderPE.Event_Code__c)){
                System.debug('----> EventCode not present');
                mapAllExceptions.put(tempOrderPE, ACFS_Constants.ERROR_CESMETADATA_MISSING); 
            }else{

                //Check if container event summary record with container number is present in container event summary map
                //if not present add to exception list
                //if present update event date/time, container location
                if(tempOrderPE.Event_Source__c == ACFS_Constants.EVENTSOURCE_MAXIMAS){
                    If(!mapContainerEventSummary.containsKey(tempOrderPE.Container_Key__c)){
                        mapAllExceptions.put(tempOrderPE, ACFS_Constants.ERROR_CES_MISSING);
                    }else{
                        updateContainerEventSummary(tempOrderPE,mapContainerEventSummary.get(tempOrderPE.Container_Key__c));
                    }
                }else if (tempOrderPE.Event_Source__c == ACFS_Constants.EVENTSOURCE_1STOP) {
                    
                    
                    If(!mapContainerEventSummary.containsKey(tempOrderPE.Comtrac_Ref_Id__c)){
                        mapAllExceptions.put(tempOrderPE, ACFS_Constants.ERROR_CES_MISSING);
                    }else{
                        ACFS_Container_Event_Summary__c updateSummaryRec = mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c);
                        boolean canUpdateCES =  canUpdateContainerEventSummary(updateSummaryRec);
                        if(canUpdateCES) updateOnStopInformationOnCES(tempOrderPE);						                
                    }
                }
            }            
        }
        System.debug('---->Before In summary record greater than zero');
        // update container event summary records
        if(!mapCESToUpdateById.isEmpty()){
            Database.SaveResult[] srList = Database.update(mapCESToUpdateById.values(), false);
            
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    System.debug('@Save Summary after'+JSON.serialize(sr));
                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                    UTIL_Logging.logException(exLog);  
                }
            }
        }
        
        if(!mapAllExceptions.isEmpty()){
            buildExceptionLogs(mapAllExceptions);            
        }
        //update Import preadvice event parent/source
        if(!mapContainer.isEmpty()){
            updateContainerRecords();
        }
        if(!mapStaging.isEmpty()){
            updateStagingRecords();
        }
        if(!mapPreorder.isEmpty()){
            updatePreorderRecords();
        }        
    }  

    
    public static void updateOnStopInformationOnCES(ACFS_Order_ContainerEvent__e tempOrderPE){
        //Prepare list of comtrac events
        List<String> comTracEventList = new List<String>{ACFS_Constants.EVENTCODEDEV_IMPORTPREADVICE,
            ACFS_Constants.EVENTCODEDEV_ACTUALVESSELARRIVAL,
            ACFS_Constants.EVENTCODEDEV_DISCHARGED
            };
                // Get Port Name from container event summary
                String containerPortName = (mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c).Linked_Parent_Record_Port_Name__c); 
        //Get Port Name from the event
        String eventPortName = (tempOrderPE.DischargePort__c);
        //get current Event
        String currentEvent = mapEventCodeFields.get(tempOrderPE.Event_Code__c).DeveloperName;
        //check if this is on board vessel event
        boolean isImportPreAdviceEvent = mapEventCodeFields.get(tempOrderPE.Event_Code__c).DeveloperName == ACFS_Constants.EVENTCODEDEV_IMPORTPREADVICE;
        boolean isPortMatch = (String.isNotBlank(containerPortName) 
                               && String.isNotBlank(eventPortName)
                               && containerPortName.equalsIgnoreCase(eventPortName));
        
        
        ACFS_Order_ContainerEvent__e platformEventRec = tempOrderPE;
        ACFS_Container_Event_Summary__c updateSummaryRec = mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c);
        
        System.debug('@ before comTracEventList comTracEventList'+ JSON.serialize(comTracEventList));
        System.debug('@ before comTracEventList containerPortName'+ JSON.serialize(containerPortName));
        System.debug('@ before comTracEventList eventPortName'+ JSON.serialize(eventPortName));
        System.debug('@ before comTracEventList currentEvent'+ JSON.serialize(currentEvent));
        System.debug('@ before comTracEventList isImportPreAdviceEvent'+ JSON.serialize(isImportPreAdviceEvent));
        System.debug('@ before comTracEventList isPortMatch'+ JSON.serialize(isPortMatch));
        System.debug('@ before comTracEventList updateSummaryRec.Extra__c'+ JSON.serialize(updateSummaryRec.Extra__c));
        System.debug('@ before comTracEventList platformEventRec.Extra__c'+ JSON.serialize( platformEventRec.Extra__c));
        
        
        //If eventcode is one of comtrac event then 
        if(comTracEventList.contains(currentEvent)){
            System.debug('@ after comTracEventList currentEvent'+ JSON.serialize(currentEvent));
            
            //Check If Port matches then process event [avoid multiple comtrac events]
            if(isPortMatch){
                System.debug('@ after comTracEventList isPortMatch'+ JSON.serialize(isPortMatch));
                updateContainerEventSummary(tempOrderPE,mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c));
            }
            else{
                System.debug('@ after comTracEventList isPortMatch else'+ JSON.serialize(isPortMatch));
                updateContainerEventSummaryPayload(tempOrderPE,mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c));
            }
            
            //If the event is pre advice event then process container update
            if(isPortMatch){   
                System.debug('@ before comTracEventList isImportPreAdviceEvent'+ JSON.serialize(isImportPreAdviceEvent));
                If(String.isNotBlank(mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c).Linked_ParentRecordId__c)){
                    mapParentSource(tempOrderPE ,mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c).Linked_ParentRecordId__c );
                }
                If(String.isNotBlank(mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c).Linked_SourceRecordId__c)){
                    mapParentSource(tempOrderPE ,mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c).Linked_SourceRecordId__c );
                }   
            }
        }else{
            updateContainerEventSummary(tempOrderPE,mapContainerEventSummary.get(tempOrderPE.Comtrac_Ref_Id__c));
        }
        
    }
    
    /**
* @description : Update Event DateTime Field, Movement Code in Container Event Summary
*                Set Port Fields for Event Code 3310
*                Reset Port Fields for Event Code 3311
*                Set Latest Customs Status for Event Code CARST
* @author : TQDev | 11-26-2020 
* @param : Platform Event, Container Event Summary 
**/
    public static void updateContainerEventSummaryPayload(ACFS_Order_ContainerEvent__e platformEventRec,ACFS_Container_Event_Summary__c updateSummaryRec ){
        try {
            //If multiple events for the same container event summary are published, get the updated container event summary record 
            if(mapCESToUpdateById.containsKey(updateSummaryRec.Id)){
                updateSummaryRec = mapCESToUpdateById.get(updateSummaryRec.Id);
            }
            
            
            DateTime currenttime = DateTime.now();
			String strConvertedDate = currenttime.format('MM/dd/yyyy HH:mm:ss', 'Australia/Sydney');
            
            //Update incoming payload in Extra__c field
            if((String.IsNotBlank(updateSummaryRec.Extra__c) && String.IsNotBlank(platformEventRec.Extra__c))){
                updateSummaryRec.Extra__c = updateSummaryRec.Extra__c + currenttime +' {'+ + platformEventRec.Extra__c +'}';
            }else{
                updateSummaryRec.Extra__c = currenttime +  '  {'+ platformEventRec.Extra__c  +'}';
            }
            
             if(String.IsNotBlank(platformEventRec.X1Stop_AQISHOLD__c)){
              updateSummaryRec.AQISHOLD__c = platformEventRec.X1Stop_AQISHOLD__c;
            }
            //add container event summary to update
            mapCESToUpdateById.put(updateSummaryRec.Id,updateSummaryRec);
            System.debug('@-----> Updated updateContainerEventSummaryPayload Record:' + updateSummaryRec  );
            
        }catch(Exception ex) {
            //Catch exception if field name is configured is present in the record
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CES_ERROR,'updateContainerEventSummary' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);
        } 

    }


	/**
* @description : Update Event DateTime Field, Movement Code in Container Event Summary
*                Set Port Fields for Event Code 3310
*                Reset Port Fields for Event Code 3311
*                Set Latest Customs Status for Event Code CARST
* @author : TQDev | 11-26-2020 
* @param : Platform Event, Container Event Summary 
**/
    public static void updateContainerEventSummary(ACFS_Order_ContainerEvent__e platformEventRec, ACFS_Container_Event_Summary__c updateSummaryRec ){
         try {
		
			// 1. Get latest summary record
            //If multiple events for the same container event summary are published, get the updated container event summary record 
            if(mapCESToUpdateById.containsKey(updateSummaryRec.Id)){
                updateSummaryRec = mapCESToUpdateById.get(updateSummaryRec.Id);
            }
			
			System.debug('@@ platformEventRec'+ JSON.serialize(platformEventRec));
             System.debug('@@ updateSummaryRec'+ JSON.serialize(updateSummaryRec));
			// 2. Get latest summary record
			//Need Two Maps
			//a. Map of Event Code to MDT - mapEventCodeFields
			//b. Map of EvnetCode+MovementCode to MDT - mapEventCodeContainerLocation

			If((String.isNotBlank(platformEventRec.Movement_Code__c))){
                
				//find from 2nd map
				String eventandMovementCode = platformEventRec.Event_Code__c + platformEventRec.Movement_Code__c;
				ACFS_EventCode_FieldMapping__mdt tempContainerCMT = new ACFS_EventCode_FieldMapping__mdt();
				tempContainerCMT = mapEventCodeContainerLocation.get(eventandMovementCode);

                //If event code and movement code combination is not available in metadata then try finding just event code
                if(tempContainerCMT == null){
                    String eventCode = platformEventRec.Event_Code__c;
                    System.debug('@ if event Code' + eventCode);
                    tempContainerCMT = mapEventCodeFields.get(eventCode);
                    tempContainerCMT = (String.isNotBlank(tempContainerCMT.Movement_Code__c) && (platformEventRec.Movement_Code__c != tempContainerCMT.Movement_Code__c))? null : tempContainerCMT;
                }
				updatePlatformEventDetails(tempContainerCMT,platformEventRec,updateSummaryRec);
			}else{
				//try to find from 1st map
				String eventCode = platformEventRec.Event_Code__c;
                System.debug('@ else event Code' + eventCode);
				ACFS_EventCode_FieldMapping__mdt tempContainerCMT = new ACFS_EventCode_FieldMapping__mdt();
                
                if(railEventCodes.contains(platformEventRec.Event_Code__c)){
                    String uniqueStr = platformEventRec.Event_Code__c + platformEventRec.Job_Type__c + platformEventRec.Branch_Code__c;
                    tempContainerCMT = mapRailEvtCodeMDT.get(uniqueStr);
                } else {
                    tempContainerCMT = mapEventCodeFields.get(eventCode);
                }
				
                updatePlatformEventDetails(tempContainerCMT,platformEventRec,updateSummaryRec);
                
			}
			
             if(String.IsNotBlank(platformEventRec.X1Stop_AQISHOLD__c)){
              updateSummaryRec.AQISHOLD__c = platformEventRec.X1Stop_AQISHOLD__c;
            }
			
			//3. Update incoming payload in Extra__c field
            if((String.IsNotBlank(updateSummaryRec.Extra__c) && String.IsNotBlank(platformEventRec.Extra__c))){
                updateSummaryRec.Extra__c = updateSummaryRec.Extra__c + ' , ' + platformEventRec.Extra__c;
            }else{
                updateSummaryRec.Extra__c = platformEventRec.Extra__c; 
            }

			//Set Truck Id
			updateSummaryRec.TruckID__c = platformEventRec.TruckID__c;	
			
			//4.PORTTIMESLOT Fields SET and RESET
            //Set CARST Custom Status
            updateSummaryRec = setPortAndCarstFields(updateSummaryRec,platformEventRec);
			
            //5.add container event summary to update
            mapCESToUpdateById.put(updateSummaryRec.Id,updateSummaryRec);
            System.debug('-----> Updated Summary Record:' + updateSummaryRec  );
			
			
        }catch(Exception ex) {
            //Catch exception if field name is configured is present in the record
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);
        }    
    
    }
    
    public static void updatePlatformEventDetails(ACFS_EventCode_FieldMapping__mdt tempContainerCMT,
                                                  	ACFS_Order_ContainerEvent__e platformEventRec,
                                                 		ACFS_Container_Event_Summary__c updateSummaryRec){
        
				if(tempContainerCMT!=null && tempContainerCMT.Active__c){
				
					//Stamp Event DateTime for the event      
					updateSummaryRec.put(tempContainerCMT.DateTime_Field_API_Name__c, platformEventRec.Event_Date_Time_Text__c );
                    
                    //Stamp if the event is an key event
                    if(String.isNotBlank(tempContainerCMT.Container_KeyDateField_API__c)){
                        //updateSummaryRec.put(tempContainerCMT.Container_KeyDateField_API__c, platformEventRec.Event_Date_Time_Text__c);

                        // AP-1406
                        if(tempContainerCMT.Container_KeyDateField_API__c.contains(',')){

                            List<String> apiList  = tempContainerCMT.Container_KeyDateField_API__c.split(',');
                            for(String apiField : apiList){
                                updateSummaryRec.put(apiField.trim(), platformEventRec.Event_Date_Time_Text__c);
                            }
                        }else{
                            updateSummaryRec.put(tempContainerCMT.Container_KeyDateField_API__c, platformEventRec.Event_Date_Time_Text__c);
                        } 
                    }

                    if(String.isNotBlank(platformEventRec.Branch_Code__c)){ //AP-1169
                        updateSummaryRec.Branch_Code__c = platformEventRec.Branch_Code__c;
                    }

                    if(String.isNotBlank(platformEventRec.Job_Type__c)){ //AP-1169
                        updateSummaryRec.Job_Type__c = platformEventRec.Job_Type__c;
                    }  
                     
                                     
					String source = tempContainerCMT.Source__c;
                    
					if(String.isNotBlank(source) && source.equalsIgnoreCase(ACFS_Constants.EVENTSOURCE_ACTIVITY)){
                        
					//Update container location status if movement code not applicable - 1Stop events, update container key date time
					updateSummaryRec.Container_Location__c = tempContainerCMT.Current_Location__c;
                    
                   If((String.isNotBlank(platformEventRec.Movement_Code__c))){
                        //Update Movement field 
                    updateSummaryRec.put(tempContainerCMT.Movement_Field_API_Name__c, platformEventRec.Movement_Code__c );
                   }
                    
                    //Update Container Status
                    updateSummaryRec.Container_Status__c = tempContainerCMT.Container_Status__c;
                    
                    //Update Truck ETA Reference
                    updateSummaryRec.Truck_ETA_Calc_Reference__c = tempContainerCMT.Truck_ETA_Calc_Reference__c; 
                    
                  //Update Delivery from and Delivery To
                    updateSummaryRec.Pickup_From__c = tempContainerCMT.Pickup_From__c;
                    updateSummaryRec.Deliver_To__c = tempContainerCMT.Deliver_To__c;  
                    
                    //Add Event code value
                    if(String.isNotBlank(tempContainerCMT.Event_Code_Field_API_Name__c)){
                      updateSummaryRec.put(tempContainerCMT.Event_Code_Field_API_Name__c, platformEventRec.Event_Code__c );  
                    } //end of 
                        
                  //AP-1035 Changes
                    updateSummaryRec.Activity_Event_Code_Latest__c = platformEventRec.Event_Code__c;
                    updateSummaryRec.Activity_Movement_Code_Latest__c = platformEventRec.Movement_Code__c;

                   
                    updateSummaryRec.Activity_Update_Latest__c = System.now();
                    updateSummaryRec.Container_Location_Category__c = tempContainerCMT.Container_Location_Category__c;
                    updateSummaryRec.Customs_ICS_Calc_Reference__c = tempContainerCMT.Customs_ICS_Calc_Reference__c;
                    
                    setKeyEventsFlag(tempContainerCMT,updateSummaryRec);

                   //1Stop APi related update
                   
                   
                  if(String.IsNotBlank(platformEventRec.X1Stop_AQISHOLD__c)){
                   updateSummaryRec.AQISHOLD__c = platformEventRec.X1Stop_AQISHOLD__c;
                  }


                  }//end of source if 
				}   
                                                            
 		 if(tempContainerCMT==null){
                Exception_Log__c exceptionRec = new Exception_Log__c();
                exceptionRec.Class_Name__c = ACFS_Constants.CLASSNAME_CES_ERROR;
                exceptionRec.Method_Name__c = ACFS_Constants.METHODNAME_CES_ERROR;
                exceptionRec.Exception_Code__c = platformEventRec.Event_Code__c +'_'+platformEventRec.Movement_Code__c;
                exceptionRec.Exception_Type__c = platformEventRec.Event_Source__c;
                exceptionRec.Severity__c = ACFS_Constants.WARNING;
                exceptionRec.Exception_Description__c =  ACFS_Constants.ERROR_CESMETADATA_MOV_MISSING;
                exceptionRec.Exception_Details__c = 'Event Code : ' + platformEventRec.Event_Code__c + ' Movement Code: ' + platformEventRec.Movement_Code__c + ' Extra__c: ' + platformEventRec.Extra__c ;
        	    listOfExceptions.add(exceptionRec);    
         }
        
    }
    
    public static void setKeyEventsFlag(ACFS_EventCode_FieldMapping__mdt tempContainerCMT,
                                        ACFS_Container_Event_Summary__c updateSummaryRec){         
		String keyEvent = tempContainerCMT.Key_Container_Events__c;
                                            
		if(String.isNotBlank(keyEvent) && keyEventMap!=null){
             Set<String> keyContainerEvents = keyEventMap.keySet();
             boolean containsKeyEvent = keyContainerEvents.contains(keyEvent);
                if(containsKeyEvent){
                    String keyEventField = keyEventMap.get(keyEvent);
                    if(String.isNotBlank(keyEventField)){
                        updateSummaryRec.put(keyEventField, true);
                        String eventCode = String.isBlank(updateSummaryRec.Activity_Event_Code_Latest__c)?'':updateSummaryRec.Activity_Event_Code_Latest__c;
                        String movementCode = String.isBlank(updateSummaryRec.Activity_Movement_Code_Latest__c)?'':updateSummaryRec.Activity_Movement_Code_Latest__c; 
                        //Construct log
                        String logKeyEvent = keyEvent + '|'+updateSummaryRec.get(tempContainerCMT.DateTime_Field_API_Name__c)+'|'+eventCode +'|' + movementCode
                            				 +'|' + updateSummaryRec.Container_Location_Category__c  +'|' + updateSummaryRec.Container_Location__c +'\n';
                            
                        updateSummaryRec.Key_Event_Log__c = String.isNotBlank(updateSummaryRec.Key_Event_Log__c)?
                                                                                updateSummaryRec.Key_Event_Log__c +  logKeyEvent:
                                                                                    logKeyEvent;
                        															
                    }
                }
       
        }                                    
        
        
    }
    
    /**
* @description : To get Parent id mapping based on the objectname
* @author : TQDev | 11-26-2020 
* @param : Platform Event, Linked Parent/Source Id from Container Event Summary
**/
    public static void mapParentSource(ACFS_Order_ContainerEvent__e thisPERec,String linkedId){
        System.debug('------>Object' + String.ValueOf(Id.ValueOf(linkedId).getsobjecttype()));
        If(String.ValueOf(Id.ValueOf(linkedId).getsobjecttype()) == ACFS_Constants.OBJECTAPI_ACFSCONTAINER){
            mapContainer.put(Id.ValueOf(linkedId), thisPERec);
        }else if(String.ValueOf(Id.ValueOf(linkedId).getsobjecttype()) == ACFS_Constants.OBJECTAPI_STAGING){
            mapStaging.put(Id.ValueOf(linkedId), thisPERec);
        }else if(String.ValueOf(Id.ValueOf(linkedId).getsobjecttype()) == ACFS_Constants.OBJECTAPI_PREORDER){
            mapPreorder.put(Id.ValueOf(linkedId), thisPERec);
        }       
        System.debug('------>MapContainer:' + mapContainer);
        System.debug('------>MapPreorder:' + mapPreorder);
        System.debug('------>Mapstaging:' + mapStaging);
    }
    
    /**
* @description : Set Port Fields for Event Code 3310
*                Reset Port Fields for Event Code 3311
*                Set Latest Customs Status for Event Code CARST
* @author : TQDev | 11-26-2020 
* @param : Platform Event, Container Event Summary 
**/
    public static ACFS_Container_Event_Summary__c setPortAndCarstFields(ACFS_Container_Event_Summary__c inputSummaryRec, ACFS_Order_ContainerEvent__e currentPERec){         
        System.debug('-----> Event Code Dev Name:' + mapEventCodeFields.get(currentPERec.Event_Code__c).DeveloperName);
        String eventCodeDevName = mapEventCodeFields.get(currentPERec.Event_Code__c).DeveloperName ;
                           

        If(eventCodeDevName == ACFS_Constants.EVENTCODEDEV_PORTTIMESLOT_SET) { 
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTTIMESLOTFROM ,currentPERec.Port_TimeSlot_From_Text__c );
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTTIMESLOTTO ,currentPERec.Port_TimeSlot_To_Text__c );
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTREFNumber ,currentPERec.Port_Reference_Number__c);
        }else if(eventCodeDevName == ACFS_Constants.EVENTCODEDEV_PORTTIMESLOT_RESET)  {
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTTIMESLOTFROM , Null );
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTTIMESLOTTO , Null );
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_PORTREFNumber , Null);
        }else If(eventCodeDevName == ACFS_Constants.EVENTCODEDEV_CARST) {
            inputSummaryRec.put(ACFS_Constants.FIELDAPI_CES_CUSTOMSTATUS ,currentPERec.CARST__c );
        }
        return inputSummaryRec;
    }
    
    /**
* @description : Build exceptionlog records for exceptions
* @author : TQDev | 11-26-2020 
* @param : Map of Exceptions
**/
    public static void buildExceptionLogs(Map<ACFS_Order_ContainerEvent__e, String> mapCreateExceptions){
        for(ACFS_Order_ContainerEvent__e errorEvent : mapCreateExceptions.keySet()){
            Exception_Log__c exceptionRec = new Exception_Log__c();
            exceptionRec.Class_Name__c = ACFS_Constants.CLASSNAME_CES_ERROR;
            exceptionRec.Method_Name__c = ACFS_Constants.METHODNAME_CES_ERROR;
            exceptionRec.Exception_Code__c = errorEvent.Event_Code__c;
            exceptionRec.Exception_Type__c = errorEvent.Event_Source__c;
            exceptionRec.Severity__c = ACFS_Constants.ERROR;
            exceptionRec.Exception_Description__c = mapCreateExceptions.get(errorEvent);
            exceptionRec.Exception_Details__c = 'Event Code : ' + errorEvent.Event_Code__c + ' Movement Code: ' + errorEvent.Movement_Code__c + ' Extra__c: ' + errorEvent.Extra__c ;
            listOfExceptions.add(exceptionRec);
        }
        if(listOfExceptions.size()>0){
            insert listOfExceptions;
        }
    }
    
    /**
* @description : Update Parent Container Records for IMPORT PREADVICE Event
* @author : TQDev | 11-26-2020 
* @param :  
**/
    public static void updateContainerRecords(){
        for(ACFS_Container__c containerRec :[SELECT Id, X1Stop_VesselId__c, X1Stop_VesselName__c,X1Stop_VoyageNo__c 
                                             FROM ACFS_Container__c
                                             WHERE Id IN :mapContainer.keySet() AND ( Collected_from_Wharf__c = FALSE OR Discharged_Off_Vessel__c = FALSE) 
                                             AND CC_Status__c NOT IN:ccStatusList])
       {
            if(String.isNotBlank(mapContainer.get(containerRec.Id).Lloyds_Number__c)){
                //  containerRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELID  , mapContainer.get(containerRec.Id).Lloyds_Number__c);
                //AP-767 changes
                containerRec.put(ACFS_Constants.FIELDAPI_COMTRAC_VESSELID  , mapContainer.get(containerRec.Id).Lloyds_Number__c);
            }
            if(String.isNotBlank(mapContainer.get(containerRec.Id).Voyage_Number__c)){
                //Reverting changes done for AP-1113
                //containerRec.put(ACFS_Constants.FIELDAPI_1STOP_VOYAGENO  , mapContainer.get(containerRec.Id).Voyage_Number__c);
                //AP-767 changes
                containerRec.put(ACFS_Constants.FIELDAPI_COMTRAC_VOYAGENO  , mapContainer.get(containerRec.Id).Voyage_Number__c);
            }
            if(String.isNotBlank(mapContainer.get(containerRec.Id).Vessel_Name__c)){
                // containerRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELNAME , mapContainer.get(containerRec.Id).Vessel_Name__c);
                //AP-767 changes
                containerRec.put(ACFS_Constants.FIELDAPI_COMTRAC_VESSELNAME , mapContainer.get(containerRec.Id).Vessel_Name__c);
            }
            if(String.isNotBlank(mapContainer.get(containerRec.Id).DischargePort__c)){
                //AP-767 changes
                containerRec.put(ACFS_Constants.FIELDAPI_COMTRAC_DISCHARGEPORT , mapContainer.get(containerRec.Id).DischargePort__c);
            }
            
            if(String.isNotBlank(mapContainer.get(containerRec.Id).Lloyds_Number__c) ||
               String.isNotBlank(mapContainer.get(containerRec.Id).Voyage_Number__c)||
               String.isNotBlank(mapContainer.get(containerRec.Id).Vessel_Name__c)){
                   mapContainerToUpdate.put(containerRec.Id, containerRec);            
               }
        }
        if(!mapContainerToUpdate.isEmpty()){
            System.debug('---->In container update');
            Database.SaveResult[] srList = Database.update(mapContainerToUpdate.values(), false);
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                    UTIL_Logging.logException(exLog);  
                }
            }
        }
    }
    
    /**
* @description : Update Parent PreOrder Records for IMPORT PREADVICE Event
* @author : TQDev | 11-26-2020 
* @param :  
**/
    public static void updatePreorderRecords(){
        for(Preorder__c preorderRec :[SELECT Id, X1Stop_VesselId__c, X1Stop_VesselName__c,X1Stop_VoyageNo__c 
                                      FROM Preorder__c
                                      WHERE Id IN :mapPreorder.keySet()])
        {
            if(String.isNotBlank(mapPreorder.get(preorderRec.Id).Lloyds_Number__c)){
                preorderRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELID  , mapPreorder.get(preorderRec.Id).Lloyds_Number__c);
            }
            if(String.isNotBlank(mapPreorder.get(preorderRec.Id).Voyage_Number__c)){
                preorderRec.put(ACFS_Constants.FIELDAPI_1STOP_VOYAGENO  , mapPreorder.get(preorderRec.Id).Voyage_Number__c);
            }
            if(String.isNotBlank(mapPreorder.get(preorderRec.Id).Vessel_Name__c)){
                preorderRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELNAME , mapPreorder.get(preorderRec.Id).Vessel_Name__c);
            }
            if(String.isNotBlank(mapPreorder.get(preorderRec.Id).Lloyds_Number__c)||
               String.isNotBlank(mapPreorder.get(preorderRec.Id).Voyage_Number__c)||
               String.isNotBlank(mapPreorder.get(preorderRec.Id).Vessel_Name__c)){
                   mapPreOrderToUpdate.put(preorderRec.Id, preorderRec); 
               }
            
        }
        if(!mapPreOrderToUpdate.isEmpty()){
            System.debug('---->In preorder update');
            Database.SaveResult[] srList = Database.update(mapPreOrderToUpdate.values(), false);
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                    UTIL_Logging.logException(exLog);  
                }
            }
        }
    }
    
    
    /**
* @description : Update Parent Staging Records for IMPORT PREADVICE Event
* @author : TQDev | 11-26-2020 
* @param :  
**/
    public static void updateStagingRecords(){
        for(Staging_Container__c stagingRec :[SELECT Id, X1Stop_VesselId__c, X1Stop_VesselName__c,X1Stop_VoyageNo__c 
                                              FROM Staging_Container__c
                                              WHERE Id IN :mapStaging.keySet()])
        {
            if(String.isNotBlank(mapStaging.get(stagingRec.Id).Lloyds_Number__c)){
                stagingRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELID  , mapStaging.get(stagingRec.Id).Lloyds_Number__c);
            }
            if(String.isNotBlank(mapStaging.get(stagingRec.Id).Voyage_Number__c)){
                stagingRec.put(ACFS_Constants.FIELDAPI_1STOP_VOYAGENO  , mapStaging.get(stagingRec.Id).Voyage_Number__c);
            }
            if(String.isNotBlank(mapStaging.get(stagingRec.Id).Vessel_Name__c)){
                stagingRec.put(ACFS_Constants.FIELDAPI_1STOP_VESSELNAME , mapStaging.get(stagingRec.Id).Vessel_Name__c);
            }
            if(String.isNotBlank(mapStaging.get(stagingRec.Id).Lloyds_Number__c) ||
               String.isNotBlank(mapStaging.get(stagingRec.Id).Voyage_Number__c) ||
               String.isNotBlank(mapStaging.get(stagingRec.Id).Vessel_Name__c)){
                   mapStagingToUpdate.put(stagingRec.Id, stagingRec);         
               }
        }
        if(!mapStagingToUpdate.isEmpty()){
            System.debug('---->In staging update');
            Database.SaveResult[] srList = Database.update(mapStagingToUpdate.values(), false);
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_CES_ERROR, ACFS_Constants.METHODNAME_CES_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                    UTIL_Logging.logException(exLog);  
                }
            }
        }
    }
    
    /**
* @description : Update order roll up fields
* @author : TQDev | 02-16-2021 
* @param : Trigger.newMap, Trigger.oldMap
**/
    public static void updateStatusFields(Map<Id,sObject> mapNewConRecs,Map<Id,sObject> mapOldConRecs ){
        Set<id> orderIds = new Set<id>();
        List<Order> ordersToUpdate = new List<Order>();
        List<Order> oldOrders = (List<Order>) mapOldConRecs.values();
        List<Order> newOrders = (List<Order>) mapNewConRecs.values();
        List<String> cc_order_status = new List<String>{'Error','Ready To Be Submitted','Submitted','Confirmed'};
            
            for(order order: newOrders){
                
                Integer totalContainers = (order.Total_Number_Of_Containers__c!=null)? order.Total_Number_Of_Containers__c.intValue():0;
                Integer readyTobeSubmitted = (order.Containers_Ready_To_Be_Submitted__c!=null)? order.Containers_Ready_To_Be_Submitted__c.intValue():0;
                Integer numberOfConfimredContainers = (order.Confirmed_Containers__c!=null)? order.Confirmed_Containers__c.intValue():0;
                
                
                Order previousOrder = (Order)(mapOldConRecs.get(order.Id));
                
                String previousStatus = previousOrder.CC_Order_Status__c;
                String currentStatus = order.CC_Order_Status__c;
                
                boolean prvStatusIsNotSubmitted = String.isNotBlank(previousStatus)?((!cc_order_status.contains(previousStatus))?true:false):true;
                boolean curStatusIsNotSubmitted = String.isNotBlank(currentStatus)?((!cc_order_status.contains(currentStatus))?true:false):true;
                
                boolean deliveryLocationMismatch = order.Delivery_Location_Mismatch__c;
                
                boolean previousStatusIsNotConfirmed =  String.isNotBlank(previousStatus)?(!previousStatus.equalsIgnoreCase('Confirmed')?true:false):true;
                boolean currentStatusIsNotConfirmed =  String.isNotBlank(currentStatus)?(!currentStatus.equalsIgnoreCase('Confirmed')?true:false):true;
                
                boolean prvIgnoreSubmitStatus = previousOrder.CC_Auto_Submit_Ignore__c;
                boolean ignoreSubmitStatus = order.CC_Auto_Submit_Ignore__c;
                
                if(ignoreSubmitStatus){
                    order.CC_Order_Status__c = 'Pending';
                }
                
                //Order is changing
                if(prvIgnoreSubmitStatus && !ignoreSubmitStatus){
                    order.CC_Order_Status__c = 'Processing';
                }
               

            
                
                if(totalContainers>0 && prvStatusIsNotSubmitted && curStatusIsNotSubmitted
                   && !deliveryLocationMismatch
                   && !ignoreSubmitStatus){
                       if(totalContainers == readyTobeSubmitted){
                         order.CC_Order_Status__c = 'Ready To Be Submitted';
                         order.CC_Order_Status_Last_Updated_Date_Time__c = DateTime.now();
                       }else if(order.Timezone__c != null && order.Timezone__c.contains('Pacific/') && Label.PUBLISH_TRUCKMATE_EVENT == 'YES'){
                        order.CC_Order_Status__c = 'Ready for Truckmate Submission';
                        order.CC_Order_Status_Last_Updated_Date_Time__c = DateTime.now();
                       }
                       
                   }

                
                if(totalContainers>0 && totalContainers == numberOfConfimredContainers && previousStatusIsNotConfirmed && currentStatusIsNotConfirmed){                   
                    order.CC_Order_Status__c = 'Confirmed';

                }
                
            }
        
    }
    
    
    public static boolean canUpdateContainerEventSummary(ACFS_Container_Event_Summary__c updateSummaryRec){
        
        boolean canUpdateCES = true;
        try{
            //This should be false for updating CES
            boolean collectedFromWharf = updateSummaryRec.Collected_from_Wharf__c;
            //This should be false for updating CES
            boolean dischargedOffVessel = updateSummaryRec.Discharged_Off_Vessel__c;
            //Status should not be in the list
            String status = String.isNotBlank(updateSummaryRec.CC_Status__c)?updateSummaryRec.CC_Status__c:'';
            boolean ccStatusClosed = ccStatusList.contains(status);
            
            canUpdateCES = !(collectedFromWharf || dischargedOffVessel || ccStatusClosed);
        }Catch(Exception exp){
            
        }        
        
        return canUpdateCES;
        
    }
}