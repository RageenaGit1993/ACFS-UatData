/**
 * @description       : Create 
 * @author            : TQDev
 * @TestClass		  : ACFS_ContainerServiceTest
 * @group             : 
 * @last modified on  : 10-18-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-27-2020   TQDev   							Initial Version
 * 2.0	 02-16-2020   TQDev								Update CES Timezone method
 * 3.0	 17-06-2022	  TQDev								Updated updateContainerJourneyTime method
**/

public class ACFS_ContainerService {
	
    /**
    * @description : Generate unique Comtrac Reference Id
    * @author : TQDev | 11-27-2020 
    * @param : Trigger.new list
    **/
    public static void createComtracIdForContainer(List<ACFS_Container__c> listContainerRecs){
        for(ACFS_Container__c containerRec : listContainerRecs){
            boolean containerNameHasExportPrefix = String.isNotBlank(containerRec.Name) && containerRec.Name.startsWith('EXPORT-');
            if(!containerNameHasExportPrefix){
                containerRec.Comtrac_Ref_Id__c = ACFS_Utilities.getUUID(containerRec.Name);
            }            
        }
    }
    
    /**
    * @description : Get set of Trigger.new ids and call future method
    * @author : TQDev | 11-30-2020 
    * @param : Trigger.New Map
    **/
    public static void processAndCreateCESForContainer(Map<Id, SObject> mapContainerRecs){
        createCESRecordForContainer(mapContainerRecs.keySet());
    }
    
    /**
    * @description : Future method to create Container Event Summary and link container event summary to Container
    * @author : TQDev | 11-27-2020 
    * @param : Container Ids
    **/
    @Future
    public static void createCESRecordForContainer(Set<Id> containerIds){
        //1.If converted from PreOrder and staging order
        //Check for IsConverted check box
        //Update Linked Parent Id from PreOrder/Staging to ACFS_Container
        //Update Linked Source Id to Original Linked Parent Id
        //Get CES record from PreOrder/Staging dont create CES record, 
        /***********INCLUDE LOGIC **************/
        //2.If created from ACFS_Order
        //Check for IsConverted checkbox
        //If CES Record Id is blank
        try{
            List<ACFS_Container_Event_Summary__c> listCESToCreate = new List<ACFS_Container_Event_Summary__c>();
            Set<Id> setCESIds = new Set<Id>();
            List<ACFS_Container__c> listContainerToUpdate = new List<ACFS_Container__c>();
            Map<Id, ACFS_Container__c> mapCESContainer = new Map<Id, ACFS_Container__c>();
            Map<Id, ACFS_Container__c> mapContainer = new Map<Id, ACFS_Container__c>([SELECT Id, Name, Order__r.Customer_Ref__c, 
                                                                                      Customer__r.CC_Customer_Code__c, Comtrac_Ref_Id__c,
                                                                                      Container_Event_Summary__c, Timezone__c, CC_Container_Key__c, 
                                                                                      Port__r.ACFS_Code__c   
                                  													FROM ACFS_Container__c WHERE Id IN : containerIds]); 
            for(Id ContainerId : mapContainer.keySet() ){
                ACFS_Container__c containerRec = mapContainer.get(containerId);
                //Check if Container Event Summary Record is present for the container 
                //Container Event Summary Record will be present if converted from PreOrder/Staging
                If(String.isBlank(containerRec.Container_Event_Summary__c)){
                    ACFS_Container_Event_Summary__c newCESRec = new ACFS_Container_Event_Summary__c();
                    newCESRec.Container__c = containerRec.Id;
                    newCESRec.Container_Number__c = containerRec.Name;
                    newCESRec.Order_Ref_Number__c = containerRec.Order__r.Customer_Ref__c;
                    newCESRec.CC_Customer_Code__c = containerRec.Customer__r.CC_Customer_Code__c;
                    newCESRec.Timezone__c 	      = containerRec.Timezone__c;
                    newCESRec.Comtrac_Ref_Id__c   = containerRec.Comtrac_Ref_Id__c;
                    newCESRec.Linked_Parent__c    = ACFS_Constants.PICKLIST_VALUE_CONTAINER;
                    newCESRec.Linked_ParentRecordId__c = containerRec.Id;
                    newCESRec.Linked_Parent_Record_Port_Name__c = containerRec.Port__r.ACFS_Code__c;
                    newCESRec.Container_Key__c = containerRec.CC_Container_Key__c;
                    newCESRec.Container_At_Wharf_Date__c = System.Today().addDays(-21);
                    listCESToCreate.add(newCESRec);
                }else{
                    mapCESContainer.put(containerRec.Container_Event_Summary__c , containerRec);
                }
            }
            System.debug('----->ListCESToCreate:' + listCESToCreate);
            System.debug('----->mapCESContainer:' + mapCESContainer);
            if(listCESToCreate.size()>0){
                List<Database.SaveResult> insertResults = Database.insert(listCESToCreate, false);
                for(Integer i=0;i<insertResults.size();i++){
                    if (insertResults.get(i).isSuccess()){
                        setCESIds.add(insertResults.get(i).getId());
                    }else if (!insertResults.get(i).isSuccess()){
                        // DML operation failed
                        System.debug('-----> exception log');
                        UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(insertResults.get(i), ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                        UTIL_Logging.logException(exLog);
                    }
                    System.debug('----->Set Ids:' + setCESIds);
                 }                 
                for(ACFS_Container_Event_Summary__c CESRec : [SELECT Id,Linked_ParentRecordId__c
                                                              FROM ACFS_Container_Event_Summary__c 
                                                              WHERE Id IN : setCESIds]){
                    System.Debug('----->CESRec:' + CESRec);
                    ACFS_Container__c containerToUpdate = new ACFS_Container__c();
                    containerToUpdate = mapContainer.get(CESRec.Linked_ParentRecordId__c);
                    containerToUpdate.Container_Event_Summary__c = CESRec.Id;
                    System.Debug('----->ContainerToUpdate:' + containerToUpdate);
                    listContainerToUpdate.add(containerToUpdate);                                              
                }
                //update listContainerToUpdate;
                If(listContainerToUpdate.size()>0){
                    System.debug('----->ListContainerToUpdate:' + listContainerToUpdate);
                	List<Database.SaveResult> updateResults = Database.update(listContainerToUpdate, false);
                    for (Database.SaveResult sr : updateResults) {
                    	if (!sr.isSuccess()) {
                        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(sr, ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                            UTIL_Logging.logException(exLog);  
                        }
                        
        		    }                	  
                }                                   
            }            
        }catch(Exception ex) {
        	System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog);            
        }               
	}  
    
    /**
    * @description : getNewZealandContainerRecords  
    * @author : TQDev | 04-07-2025 
    **/

    public static  Map<Id, ACFS_Container__c>  getNewZealandContainerRecords(List<ACFS_Container_Event_Summary__c> newItems){
        //Set<Id> nzContainersToExclude = new Set<Id>();
        Map<Id, ACFS_Container__c> nzContainersToExclude = new Map<Id, ACFS_Container__c>();
        List<Id> containerIds = new List<Id>();
            for(ACFS_Container_Event_Summary__c summary : newItems){
                if(summary.Container__c != null){
                    containerIds.add(summary.Container__c);
                }
            }
            
            for(ACFS_Container__c container : [SELECT Id,Port__r.ACFS_Code__c FROM ACFS_Container__c Where Id IN : containerIds]){
               String acfsCode = container.Port__r.ACFS_Code__c;
               if(String.isNotBlank(acfsCode) && acfsCode.toLowerCase().contains('nz')){
                nzContainersToExclude.put(container.Id, container);
               }
               
            }
        return nzContainersToExclude;
    
    }
    
    
    /**
    * @description : Update container event summary record timezone
    * @author : TQDev | 02-16-2021 
    * @param : Trigger.newMap, Trigger.oldMap
    **/
    public static void updateContainerEventSummaryTimezone(Map<Id,sObject> mapNewConRecs,Map<Id,sObject> mapOldConRecs ){
        Set<Id> cesToUpdate = new Set<Id>();
        Map<Id, ACFS_Container__c> mapCESContainer = new Map<Id, ACFS_Container__c>();
        List<ACFS_Container_Event_Summary__c> listCESToUpdate = new List<ACFS_Container_Event_Summary__c>();
        for(Id containerId : mapNewConRecs.keySet()){
            ACFS_Container__c newContainerRec = (ACFS_Container__c)mapNewConRecs.get(containerId);
            ACFS_Container__c oldContainerRec = (ACFS_Container__c)mapOldConRecs.get(containerId);
            If(String.isNotBlank(newContainerRec.Timezone__c) &&  newContainerRec.Timezone__c != oldContainerRec.Timezone__c ){
                cesToUpdate.add(newContainerRec.Container_Event_Summary__c);
                mapCESContainer.put(newContainerRec.Container_Event_Summary__c, newContainerRec);
            }
        }
        if(cesToUpdate.size()>0){
            for(ACFS_Container_Event_Summary__c cesRec : [SELECT Id, Timezone__c
                                                          FROM ACFS_Container_Event_Summary__c 
                                                          WHERE Id IN :cesToUpdate]){
                cesRec.Timezone__c = mapCESContainer.get(cesRec.Id).TimeZone__c;
                listCESToUpdate.add(cesRec);                                             
            }
        }
        if(listCESToUpdate.size() > 0){
            update listCESToUpdate;
        }
    }
    
    /**
* @description : Update order roll up fields
* @author : TQDev | 02-16-2021 
* @param : Trigger.newMap, Trigger.oldMap
**/
    public static void updateOrderRollupFields(Map<Id,sObject> mapNewConRecs,Map<Id,sObject> mapOldConRecs ){
        Set<id> orderIds = new Set<id>();
        List<Order> ordersToUpdate = new List<Order>();
        List<ACFS_Container__c> oldContainers = (List<ACFS_Container__c>) mapOldConRecs.values();
        List<ACFS_Container__c> newContainers = (List<ACFS_Container__c>) mapNewConRecs.values();
        
        
        if(Trigger.isInsert){
            for (ACFS_Container__c container : newContainers)
                orderIds.add(container.Order__c);           
        }
        
        
        if (Trigger.isUpdate || Trigger.isDelete) {
            for (ACFS_Container__c container : oldContainers)
                orderIds.add(container.Order__c);
        }
        
        if(!orderIds.isEmpty() && orderIds.size() > 0){
           System.enqueuejob(new ACFS_UpdateOrderRollupFieldsQueueable(orderIds));   
        }  
        
    }

    /**
    * @description : Update Container Journey Time
    * @author : TQDev | 02-16-2021 
    * @param : Trigger.newMap, Trigger.oldMap
    **/
    public static void updateContainerJourneyTime(Map<Id,sObject> mapNewConRecs,Map<Id,sObject> mapOldConRecs ){

        set<Id> containersToConsider = new set<Id>();
        map<Id,ACFS_Location__c> locationMap = new map<Id,ACFS_Location__c>();
        for(Id containerId : mapNewConRecs.keySet()){
         
          try
          	{ 
                ACFS_Container__c newContainerRec = (ACFS_Container__c)mapNewConRecs.get(containerId);
                ACFS_Container__c oldContainerRec = (ACFS_Container__c)mapOldConRecs.get(containerId);
                //skip if delivery location is not present
                if(String.isBlank(newContainerRec.Delivery_Location__c)) continue;
                if(newContainerRec.Excluded_from_Delay_Flow__c) continue;
    
                boolean isDeliveryLocationChanged = (newContainerRec.Delivery_Location__c != oldContainerRec.Delivery_Location__c);
                boolean isCurrentYardChanged = String.isNotBlank(newContainerRec.ACFS_Current_Yard__c) && (newContainerRec.ACFS_Current_Yard__c != oldContainerRec.ACFS_Current_Yard__c);
                boolean isYardChanged = String.isNotBlank(newContainerRec.Yard__c) && (newContainerRec.Yard__c != oldContainerRec.Yard__c);
                
                locationMap.put(newContainerRec.Delivery_Location__c,null);
                locationMap.put(newContainerRec.Yard__c,null);
                locationMap.put(newContainerRec.ACFS_Current_Yard__c,null);
                
                //Check if any location records are changed.
                if(isDeliveryLocationChanged || isCurrentYardChanged || isYardChanged){
                    containersToConsider.add(newContainerRec.Id);
                }

            }Catch(Exception exp){
                 System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
                UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_ContainerService','updateContainerJourneyTime' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                UTIL_Logging.logException(exLog); 
            }            
        }
        //do not proceed if no location is changed.
        if(containersToConsider.isEmpty()) return;

        //Get all changed locations.
        locationMap = new map<Id,ACFS_Location__c>([SELECT Id,ACFS_Address__r.Locality__c,ACFS_Address__r.Postcode__c FROM ACFS_Location__c WHERE Id in:locationMap.keyset() AND ACFS_Address__r.Locality__c != null]);
        
        //do not proceed if no location is changed.
        if(locationMap.isEmpty()) return;

        //get list of postcode and suburbs
        set<string> suburbAndPostcodes = new set<string>();
        for(ACFS_Location__c location: locationMap.values()){
            suburbAndPostcodes.add(location.ACFS_Address__r.Locality__c);
            suburbAndPostcodes.add(location.ACFS_Address__r.Postcode__c);
        }

        //Get distance table data for the changed postcode and suburb
        map<Id,ACFS_Distance_Static_Table__c> distanceTable = new map<Id,ACFS_Distance_Static_Table__c>([
            SELECT Id,ACFS_DEPOT_POSTCODE__c, ACFS_DEPOT_SUBURB__c, DELIVERY_SUBURB__c, DELIVERY_SUBURB_POSTCODE__c,Traveltime_mins__c,Unique_Location__c FROM ACFS_Distance_Static_Table__c
            WHERE Traveltime_mins__c != null 
            AND (
                ACFS_DEPOT_SUBURB__c in:suburbAndPostcodes OR
                ACFS_DEPOT_POSTCODE__c in:suburbAndPostcodes OR
                DELIVERY_SUBURB__c in:suburbAndPostcodes OR
                DELIVERY_SUBURB_POSTCODE__c in:suburbAndPostcodes
            )
        ]); 

        //create a unique entry records from distance table.
        map<String,Decimal> travelTimeMap = new map<String,Decimal>();
        for(ACFS_Distance_Static_Table__c dist : distanceTable.values()) {
            travelTimeMap.put(dist.Unique_Location__c,dist.Traveltime_mins__c);
        }

        //Populate TravelTime
        for(Id containerId : mapNewConRecs.keySet()){
            String errorMsg = '';
          try{
                Decimal timeInMins = 0;
                ACFS_Container__c newContainerRec = (ACFS_Container__c)mapNewConRecs.get(containerId);
                ACFS_Container__c oldContainerRec = (ACFS_Container__c)mapOldConRecs.get(containerId);
    
                //proceed if locations are changed.
                if(!containersToConsider.contains(newContainerRec.Id)) continue;
              
                errorMsg += 'Please check ACFS Address/Locality/Postcode details are not blank for Yard/ACFS Current Yard/Delivery Location on Container '+newContainerRec.Name;
              
                boolean isCurrentYardChanged = String.isNotBlank(newContainerRec.ACFS_Current_Yard__c) && (newContainerRec.ACFS_Current_Yard__c != oldContainerRec.ACFS_Current_Yard__c);
    
                ACFS_Location__c srcLocation = (isCurrentYardChanged) ? locationMap.get(newContainerRec.ACFS_Current_Yard__c): locationMap.get(newContainerRec.Yard__c);
                ACFS_Location__c delLocation = locationMap.get(newContainerRec.Delivery_Location__c);
              
                String srcLoc = srcLocation.ACFS_Address__r.Postcode__c+srcLocation.ACFS_Address__r.Locality__c;
                String delLoc = delLocation.ACFS_Address__r.Postcode__c+delLocation.ACFS_Address__r.Locality__c;
                
                timeInMins = travelTimeMap.get(srcLoc+delLoc);
                mapNewConRecs.get(containerId).put('Container_Journey_Time_Mins__c',timeInMins);
              
            }Catch(Exception exp){
                System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
                UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_ContainerService','updateContainerJourneyTime - '+errorMsg, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                UTIL_Logging.logException(exLog); 
            }                
        }

    }	

    /**
    * @description : Calculate the dehire date for CES
    * @author : TQDev Amey K| 01-05-2023
    * @param : Trigger.new list
    **/
     
    public static void calculateDehireForCESContainer(List<sObject> newItems,Map<Id, SObject> oldItems){

        List<String> containerNameList = new List<String>();
        Map<String,Datetime> CESMap = new Map<String,Datetime>();

        Map<Id, ACFS_Container__c>  nzContainersToExclude = getNewZealandContainerRecords(newItems);
        Boolean hasConditionSatisfied = false;
        
        for(sObject record : newItems){
            if(Label.PUBLISH_TRUCKMATE_EVENT =='YES'){
                hasConditionSatisfied = !nzContainersToExclude.containsKey((String)record.get('Container__c')) && oldItems != null && record.get('Collected_from_DL__c') != oldItems.get((Id)record.get('Id')).get('Collected_from_DL__c');
                }else{
                hasConditionSatisfied = oldItems != null && record.get('Collected_from_DL__c') != oldItems.get((Id)record.get('Id')).get('Collected_from_DL__c');
                }

            if(hasConditionSatisfied){
                containerNameList.add((String)record.get('Container_Number__c'));
                CESMap.put((String)record.get('Container_Number__c'), (Datetime)record.get('Collected_from_DL__c'));
            }
        }
        System.debug('containerNameList --> '+containerNameList);

        if(!containerNameList.isEmpty()){
            List<sObject> containerList = [Select Id, Name, Port__c, Collected_from_Delivery_Location__c, Collection_Request_Received__c, Calculated_Dehire_Date__c from ACFS_Container__c where Name in :containerNameList];

            if(!containerList.isEmpty()){
                System.debug('Invoking containers --> '+containerList);
                String errorMsg = '';
                try{            
                    errorMsg += 'Please check the Port state or Collection Request_Received Date on Container ';
                    // Create a map of port associated with all container
                    Map<Id,String> portMap = new Map<Id,String>();
        
                    // Get All states
                    for(sObject container : containerList){
                        portMap.put(container.Id, (String)container.get('Port__c'));
                    }

                    Map<String,Set<Date>> publicHolidays = getPublicHolidaysMap(portMap);

                    System.debug('publicHolidays --> '+publicHolidays);

                    List<sObject> containerUpdateList = new List<sObject>();
                    for(sObject record : containerList){
                        
                        //System.debug('record --> '+record);
                        //System.debug('oldItems --> '+oldItems);

                        boolean isListEmpty = publicHolidays.get(portMap.get((Id)record.get('Id'))) == null ;
                        Set<Date> publicHolidayList = !isListEmpty ? publicHolidays.get(portMap.get((Id)record.get('Id'))) : new Set<Date>();
                        publicHolidayList.addAll(publicHolidays.get('National'));
                        
                        Datetime newCollectionDate = null;  
                        Integer noOfDays = 0;

                        if((Datetime)record.get('Collection_Request_Received__c') != null){
                            newCollectionDate = (Datetime)record.get('Collection_Request_Received__c');

                        }else if((Datetime)CESMap.get((String)record.get('Name')) != null){
                            newCollectionDate = (Datetime)CESMap.get((String)record.get('Name'));  
                                        
                        }                        

                        System.debug('newCollectionDate --> '+newCollectionDate);

                        if(newCollectionDate != null){
                        
                            newCollectionDate = getNextBusinessDay(newCollectionDate, publicHolidayList);

                            record.put('Calculated_Dehire_Date__c',newCollectionDate);

                            noOfDays = getDehireDays((ACFS_Container__c)record,publicHolidayList);
                            record.put('Calculated_Dehire_Days__c',noOfDays);

                            containerUpdateList.add(record);
                        }

                    }

                    if(!containerUpdateList.isEmpty()){
                        update containerUpdateList;
                    }
                }
                catch(Exception ex) {
                    System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                    UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService','calculateDehireForCESContainer - '+errorMsg, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                    UTIL_Logging.logException(exLog);           
                }  
            }
        }        
    }
    
 /**
    * @description : Calculate the Turn Around Time for CES
    * @author : Ayush M| 01-05-2023
    * @param : Trigger.new list
    **/
    
    /*public static void calculateTurnAroundForCESContainer(List<sObject> newItems,Map<Id, SObject> oldItems){
    
            List<String> containerNameList = new List<String>();
            Map<String,Datetime> CESMap = new Map<String,Datetime>();
    
            Map<Id, ACFS_Container__c>  nzContainersToExclude = getNewZealandContainerRecords(newItems);
            Boolean hasConditionSatisfied = false;
            
            for(sObject record : newItems){
                if(Label.PUBLISH_TRUCKMATE_EVENT =='YES'){
                    hasConditionSatisfied = !nzContainersToExclude.containsKey((String)record.get('Container__c')) && oldItems != null && record.get('Container_collected_from_wharf__c') != oldItems.get((Id)record.get('Id')).get('Container_collected_from_wharf__c');
                    }else{
                    hasConditionSatisfied = oldItems != null && record.get('Container_collected_from_wharf__c') != oldItems.get((Id)record.get('Id')).get('Container_collected_from_wharf__c');
                    }
    
                if(hasConditionSatisfied){
                    containerNameList.add((String)record.get('Container_Number__c'));
                    CESMap.put((String)record.get('Container_Number__c'), (Datetime)record.get('Container_collected_from_wharf__c'));
                }
            }    
            if(!containerNameList.isEmpty()){
                List<sObject> containerList = [Select Id, Name, Port__c, Collected_from_Wharf_Date_Time__c, Calculated_Collected_From_Wharf_Date__c, Cargo_Unpacked_Completed_Text__c, Turn_Around_Time__c from ACFS_Container__c where Name in :containerNameList];
    
            System.debug('containerList --> '+containerList);
                
                if(!containerList.isEmpty()){
                    System.debug('Invoking containers --> '+containerList);
                    String errorMsg = '';
                    try{            
                        errorMsg += 'Please check the Port state or Collection Request_Received Date on Container ';
                        // Create a map of port associated with all container
                        Map<Id,String> portMap = new Map<Id,String>();
            
                        // Get All states
                        for(sObject container : containerList){
                            portMap.put(container.Id, (String)container.get('Port__c'));
                        }
                        
                        Map<String,Set<Date>> publicHolidays = getPublicHolidaysMap(portMap);
    
                        System.debug('publicHolidays --> '+publicHolidays);
    
                        List<sObject> containerUpdateList = new List<sObject>();
                        for(sObject record : containerList){
                            
                            boolean isListEmpty = publicHolidays.get(portMap.get((Id)record.get('Id'))) == null ;
                            Set<Date> publicHolidayList = !isListEmpty ? publicHolidays.get(portMap.get((Id)record.get('Id'))) : new Set<Date>();
                            publicHolidayList.addAll(publicHolidays.get('National'));
                            
                            Datetime newCollectionDate = null;  
    						DateTime unpackDate = null;
                            Integer turnAroundDays = 0;
                            
                            if((Datetime)record.get('Collected_from_Wharf_Date_Time__c') != null){
                                newCollectionDate = (Datetime)record.get('Collected_from_Wharf_Date_Time__c');
                            }
                            
                            if((Datetime)record.get('Cargo_Unpacked_Completed_Text__c') != null){
                                unpackDate = (Datetime)record.get('Cargo_Unpacked_Completed_Text__c');
                            } 
       
                            if(newCollectionDate != null){
                                Boolean isHoliday;
                                isHoliday = publicHolidayList.contains(newCollectionDate.date());
                                               
                                while(isHoliday || (newCollectionDate.format('EEEEE') == 'Saturday' || newCollectionDate.format('EEEE') == 'Sunday')){
                                     newCollectionDate = newCollectionDate.addMinutes(1440);
                                     isHoliday = publicHolidayList.contains(newCollectionDate.date());
                                 }
                                
                            	Integer noOfDays = newCollectionDate.date().daysBetween(unpackDate.date());
                                Integer count = 0;
                                
                                for(Integer i=1; i<noOfDays; i++){
                                	Datetime checkDate = newCollectionDate + i;
                                	system.debug('00000000>'+checkDate);
                                    if(publicHolidayList.contains(checkDate.Date()) || (checkDate.format('EEEEE') == 'Saturday' || checkDate.format('EEEE') == 'Sunday')){
										count+=1;
                                system.debug('222222222>'+count);
                                    }
                                }
                                system.debug('1111111>'+noOfDays);
                                system.debug('222222222>'+count);
                                record.put('Calculated_Collected_From_Wharf_Date__c',newCollectionDate);
                                record.put('Turn_Around_Time__c', noOfDays - count);
    
                                containerUpdateList.add(record);
                            }
                        }
                        if(!containerUpdateList.isEmpty()){
                            update containerUpdateList;
                        }
                    }
                    catch(Exception ex) {
                        System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
                        UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService','calculateDehireForCESContainer - '+errorMsg, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
                        UTIL_Logging.logException(exLog);           
                    }  
                }
            }        
        }
     */   
    
    /**
    * @description : Calculate the dehire date excluding weekends/public holidays AP-1164
    * @author : TQDev Amey K| 11-07-2022 
    * @param : Trigger.new list
    **/
    public static void calculateDatesForContainer(List<sObject> newItems,Map<Id, SObject> oldItems){

        String errorMsg = '';
        try{            
            errorMsg += 'Please check the Port state or Collection Request_Received Date on Container ';
            // Create a map of port associated with all container
            Map<Id,String> portMap = new Map<Id,String>();
            Map<Id,String> portStateMap = new Map<Id,String>();

            // Get All states
            for(sObject container : newItems){
                portMap.put(container.Id, (String)container.get('Port__c'));
            }

            Map<String,Set<Date>> publicHolidays = getPublicHolidaysMap(portMap);

            System.debug('publicHolidays --> '+publicHolidays);

            for(sObject record : newItems){
                
                //System.debug('record --> '+record);
                //System.debug('oldItems --> '+oldItems);
                boolean isListEmpty = publicHolidays.get(portMap.get((Id)record.get('Id'))) == null ;
                Set<Date> publicHolidayList = !isListEmpty ? publicHolidays.get(portMap.get((Id)record.get('Id'))) : new Set<Date>();
                publicHolidayList.addAll(publicHolidays.get('National'));
                record = getCalculatedDehireDate(record,record.get('Id') == null ? null :oldItems.get((Id)record.get('Id')),publicHolidayList);
                record = calculateWharfExceptionNotificationDate(record,record.get('Id') == null ? null :oldItems.get((Id)record.get('Id')),publicHolidayList);
                //record = getCalculatedTurnAroundDate(record,record.get('Id') == null ? null :oldItems.get((Id)record.get('Id')),publicHolidayList);

            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService','calculateDatesForContainer - '+errorMsg, '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);           
        }   
    }

    /**
    * @description : Method to check if the Date falls on weenend or holiday AP-1164
    * @author : TQDev Amey K| 10-07-2022
    * @param : Container Record Id
    **/
    public static sObject getCalculatedDehireDate(sObject record,sObject oldRecord, Set<Date> publicHolidayList) {
        
        System.debug('publicHolidayList --> '+publicHolidayList);

        //System.debug('record --> '+record);
        //System.debug('oldRecord --> '+oldRecord);

        if(oldRecord == null || (oldRecord != null && (record.get('Port__c') != oldRecord.get('Port__c') || record.get('Collection_Request_Received__c') != oldRecord.get('Collection_Request_Received__c') || record.get('Collected_from_Delivery_Location__c') != null ))){

            Datetime newCollectionDate = null;  
            Integer noOfDays = 0;

            if((Datetime)record.get('Collection_Request_Received__c') != null){
                newCollectionDate = (Datetime)record.get('Collection_Request_Received__c');

            }else if((Datetime)record.get('Collected_from_Delivery_Location__c') != null){
                newCollectionDate = (Datetime)record.get('Collected_from_Delivery_Location__c');  
                              
            }


            if(newCollectionDate != null){
               
                newCollectionDate = getNextBusinessDay(newCollectionDate, publicHolidayList);

                record.put('Calculated_Dehire_Date__c',newCollectionDate);

                noOfDays = getDehireDays((ACFS_Container__c)record,publicHolidayList);
                record.put('Calculated_Dehire_Days__c',noOfDays);

            }
        }
         
        return record;
    }

     /**
    * @description : Method to check if the Date falls on weenend or holiday AP-1626
    * @author : TQDev Amey K| 05-05-2023
    * @param : Container Record Id
    **/
    public static sObject calculateWharfExceptionNotificationDate(sObject record,sObject oldRecord, Set<Date> publicHolidayList){

        System.debug('publicHolidayList --> '+publicHolidayList);

        //System.debug('record --> '+record);
        //System.debug('oldRecord --> '+oldRecord);

        if(oldRecord == null || (oldRecord != null && (record.get('Port_Time_Slot_TO_Date__c') != oldRecord.get('Port_Time_Slot_TO_Date__c') || record.get('Port_Time_Slot_FROM_Date__c') != oldRecord.get('Port_Time_Slot_FROM_Date__c')))){

            Date newPTSDate = null; 

            if((Datetime)record.get('Port_Time_Slot_TO_Date__c') != null){
                newPTSDate = (Date)record.get('Port_Time_Slot_TO_Date__c');

            }else if((Datetime)record.get('Port_Time_Slot_FROM_Date__c') != null){
                newPTSDate = (Date)record.get('Port_Time_Slot_FROM_Date__c');  
                              
            }

            if(newPTSDate != null){
               
                newPTSDate = getNotificationDay(newPTSDate, publicHolidayList);
                record.put('Wharf_Ex_Notification_Date__c',newPTSDate);
                record.put('Notification_Sent__c',false);
            }else{
                record.put('Wharf_Ex_Notification_Date__c',null);
                record.put('Notification_Sent__c',false);
                
            }
        }
         
        return record;

    }

    /*public static sObject getCalculatedTurnAroundDate(sObject record,sObject oldRecord, Set<Date> publicHolidayList) {
        
        System.debug('publicHolidayList --> '+publicHolidayList);

        if(oldRecord == null || (oldRecord != null && (record.get('Port__c') != oldRecord.get('Port__c') || record.get('Collected_from_Wharf_Date_Time__c') != oldRecord.get('Collected_from_Wharf_Date_Time__c')))){

            Datetime newCollectionDate = null;  
            Integer noOfDays = 0;

            if((Datetime)record.get('Collected_from_Wharf_Date_Time__c') != null){
                newCollectionDate = (Datetime)record.get('Collected_from_Wharf_Date_Time__c');
            }
            
            if(newCollectionDate != null){
                
                newCollectionDate = getNextBusinessDay(newCollectionDate, publicHolidayList);
                record.put('Calculated_Collected_From_Wharf_Date__c',newCollectionDate);
            }
        }
        return record;
    }
	*/
    
    /**
    * @description : Calculate the dehire date for CES
    * @author : TQDev Amey K| 01-05-2023
    * @param : Trigger.new list
    **/
    public static Map<String,Set<Date>> getPublicHolidaysMap(Map<Id,String> portMap){

        Map<Id,String> portStateMap = new Map<Id,String>();
        Map<String,Set<Date>> publicHolidays = new Map<String,Set<Date>>();        
        
        for(ACFS_Address__c portRegion : [Select Id, State_Code__c from ACFS_Address__c where id in: portMap.values()]){
            portStateMap.put(portRegion.Id, portRegion.State_Code__c);
        }
        
        for (Id containerId : portMap.keySet()) {
            portMap.put(containerId, portStateMap.get(portMap.get(containerId)));
        }
        System.debug('Updated portMap --> '+portMap);

        // Create a map of all the holidays related to a state
        for(ACFS_Public_Holiday_Routine__mdt holiday : [Select State__c,Holiday_Date__c FROM ACFS_Public_Holiday_Routine__mdt ]){
            Set<Date> dates;
            if(publicHolidays.get(holiday.State__c) == null ){
                dates = new Set<Date>();
                dates.add(holiday.Holiday_Date__c);
                publicHolidays.put(holiday.State__c, dates);
            }else{
                dates = publicHolidays.get(holiday.State__c);
                dates.add(holiday.Holiday_Date__c);
                publicHolidays.put(holiday.State__c, dates);
            }
        }

        return publicHolidays;
    }

    /**
    * @description : Method to calculate next Business Day
    * @author : TQDev Amey K| 01-05-2023
    * @param : Public Holidays list
    **/    
    public static Datetime getNextBusinessDay(Datetime newDate, Set<Date> publicHolidayList) {
        
        Integer nbDaysAdded = 0;
        Boolean isHoliday;

         //reset the time to mid night if the collection date is a holiday/weekend
         isHoliday = publicHolidayList.contains(newDate.date());

         Datetime dateValue = newDate.date();

         while(isHoliday || (newDate.format('EEEEE') == 'Saturday' || newDate.format('EEEE') == 'Sunday')){

                Integer minutesToAdd = 1439 - ((newDate.time().hour()*60)+newDate.time().minute());
                newDate = newDate.addMinutes(minutesToAdd > 0 ? minutesToAdd :1439); 
                isHoliday = publicHolidayList.contains(newDate.date());
         }
         
         newDate = getBusinessDate(newDate, 1, 2, publicHolidayList);

         /*do{          
             System.debug('Start nbDaysAdded --> '+nbDaysAdded +' -> '+newDate.format('EEEEE'));

             newDate = newDate.addDays(1);
             isHoliday = publicHolidayList.contains(newDate.date());

             if(!isHoliday && ((newDate.format('EEEEE') == 'Saturday' || newDate.format('EEEE') == 'Sunday') == false)){
                 nbDaysAdded++;
             }

             System.debug('End nbDaysAdded --> '+nbDaysAdded +' -> '+newDate.format('EEEEE'));
         }while (nbDaysAdded < 3);*/

         return newDate;
         
    }

     /**
    * @description : Method to calculate Notification Day
    * @author : TQDev Amey K| 05-05-2023
    * @param : Public Holidays list
    **/    
    public static Date getNotificationDay(Date newDate, Set<Date> publicHolidayList) {
        
        Integer nbDaysAdded = 0;
        Boolean isPublicHoliday;
        Boolean isHoldidayOrWeekend;         

        Datetime dateTimeValue = newDate;
        //isPublicHoliday = publicHolidayList.contains(dateTimeValue.date()); 
        //isHoldidayOrWeekend = (isPublicHoliday || ((dateTimeValue.format('EEEEE') == 'Saturday' || dateTimeValue.format('EEEE') == 'Sunday') == true));

        //if(!isHoldidayOrWeekend){  

            dateTimeValue = getBusinessDate(dateTimeValue, -1, 1, publicHolidayList);

        //}else {

           //dateTimeValue = getBusinessDate(dateTimeValue, -1, 2, publicHolidayList);
        //}         

        return dateTimeValue.date();
         
    }

    /**
    * @description : Send email Notifications on Container Updates
    * @author : TQDev | 02-05-2023 
    * @param : Trigger.newMap, Trigger.oldMap
    **/
    public static void extractNotificationContainers(Map<Id,sObject> mapNewConRecs,Map<Id,sObject> mapOldConRecs ){
        try{
            if(Label.SEND_NOTIFICATION_EMAIL == 'YES'){
                Map<String, Set<Id>> notificationMap = new Map<String, Set<Id>>();
                List<String> ntTypeNameList = new List<String>();
                Map<Id,Id> customerIdMap = new Map<Id,Id>();
                List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();

                for(Id containerId : mapNewConRecs.keySet()){
                    ACFS_Container__c newContainerRec = (ACFS_Container__c)mapNewConRecs.get(containerId);
                    ACFS_Container__c oldContainerRec = (ACFS_Container__c)mapOldConRecs.get(containerId);

                    //customerIdMap.put(containerId,newContainerRec.Customer__c);

                    //Delivery delay
                    if((newContainerRec.Is_Delayed_En_Route__c != oldContainerRec.Is_Delayed_En_Route__c && newContainerRec.Is_Delayed_En_Route__c) || 
                    (newContainerRec.Is_Delayed_In_Yard__c != oldContainerRec.Is_Delayed_In_Yard__c && newContainerRec.Is_Delayed_In_Yard__c)){

                        if(notificationMap.get('Delay Notification') != null){
                            notificationMap.get('Delay Notification').add(containerId);
                        }else{
                            notificationMap.put('Delay Notification', new Set<Id>{containerId});
                        }

                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = containerId;
                        containerWrapper.notificationType = 'Delay Notification';                
                        containerWrapper.customerId = newContainerRec.Customer__c;
                        containerWrapperList.add(containerWrapper);	
                    }

                    //Revised ETA
                    if((newContainerRec.Revised_Container_ETA__c != oldContainerRec.Revised_Container_ETA__c && newContainerRec.Revised_Container_ETA__c != null)){

                        if(notificationMap.get('Revised ETA') != null){
                            notificationMap.get('Revised ETA').add(containerId);
                        }else{
                            notificationMap.put('Revised ETA', new Set<Id>{containerId});
                        }

                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = containerId;
                        containerWrapper.notificationType = 'Revised ETA';                
                        containerWrapper.customerId = newContainerRec.Customer__c;
                        containerWrapperList.add(containerWrapper);	

                    }

                    //Delivery Reschedule
                    if((newContainerRec.Scheduling_Status__c != oldContainerRec.Scheduling_Status__c && newContainerRec.Scheduling_Status__c == 'Reschedule')){

                        if(notificationMap.get('Delivery Rescheduled') != null){
                            notificationMap.get('Delivery Rescheduled').add(containerId);
                        }else{
                            notificationMap.put('Delivery Rescheduled', new Set<Id>{containerId});
                        }

                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = containerId;
                        containerWrapper.notificationType = 'Delivery Rescheduled';                
                        containerWrapper.customerId = newContainerRec.Customer__c;
                        containerWrapperList.add(containerWrapper);	

                    }

                    //Delivery Cancelled
                    if((newContainerRec.Scheduling_Status__c != oldContainerRec.Scheduling_Status__c && newContainerRec.Scheduling_Status__c == 'Cancelled')){

                        if(notificationMap.get('Delivery Cancelled') != null){
                            notificationMap.get('Delivery Cancelled').add(containerId);
                        }else{
                            notificationMap.put('Delivery Cancelled', new Set<Id>{containerId});
                        }

                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = containerId;
                        containerWrapper.notificationType = 'Delivery Cancelled';                
                        containerWrapper.customerId = newContainerRec.Customer__c;
                        containerWrapperList.add(containerWrapper);	

                    }

                }

                for(String notificationType : notificationMap.keySet()){
                    ntTypeNameList.add(notificationType);
                }

                //Get Notification Object 
                List<Notification__c> notificationTypeListFromDB = [select Notification_Type__c, Email_Group_Type__c, Email_Template_Name__c  
                from Notification__c where Active__c = true and Notification_Type__c=:ntTypeNameList];

                System.debug('notificationTypeListFromDB extractNotificationContainers --> '+notificationTypeListFromDB);

                //Create Map of Notification Type
                List<Notification__c> notificationRecords = new List<Notification__c>();
                Map<String,List<Notification__c>> notificationTypeMap = new Map<String,List<Notification__c>>();
                List<String> emailTemplateList = new List<String>();
                for(Notification__c notification : notificationTypeListFromDB){
                    System.debug('notification --> '+notification);
                    if(notificationTypeMap.get(notification.Notification_Type__c) != null ){
                        notificationRecords = notificationTypeMap.get(notification.Notification_Type__c);
                        notificationRecords.add(notification);
                    }else{
                        notificationRecords.add(notification);
                    }
                    
                    System.debug('emailTemplateList --> '+emailTemplateList);
                    notificationTypeMap.put(notification.Notification_Type__c,notificationRecords);
                    emailTemplateList.add(notification.Email_Template_Name__c);
                }
                
                System.debug('emailTemplateList --> '+emailTemplateList);

                //get email Template ids
                List<EmailTemplate> emailTemplateListFromDB = [select id,Name from EmailTemplate where Name=:emailTemplateList];
                System.debug('emailTemplateListFromDB --> '+emailTemplateListFromDB);
                
                //create map of emailTemplate to Id
                Map<String,Id> emailTemplateToIdMap = new Map<String,Id>();
                for(EmailTemplate emailTemplate: emailTemplateListFromDB){
                    emailTemplateToIdMap.put(emailTemplate.Name,emailTemplate.Id);
                }

                System.debug('emailTemplateToIdMap --> '+emailTemplateToIdMap);

                //Enrich Container Wrapper with email template id and group tyope
                Set<String> compositeKeyList = new Set<String>();
                List<ContainerWrapper> wrapperList = new List<ContainerWrapper>();
                            
                for(ContainerWrapper wrapperObj: containerWrapperList){       
                    List<Notification__c> notifications = notificationTypeMap.get(wrapperObj.notificationType);
                    if(notifications != null){
                        for(Notification__c notification : notifications){    

                            ContainerWrapper wrapper = new ContainerWrapper();
                            wrapper.customerId = wrapperObj.customerId;  
                            wrapper.containerId = wrapperObj.containerId;    
                            wrapper.notificationType = wrapperObj.notificationType; 

                            wrapper.emailGroupType = notification.Email_Group_Type__c;
                            if(String.isNotBlank(notification.Email_Template_Name__c)){
                                wrapper.emailTemplateId = emailTemplateToIdMap.get(notification.Email_Template_Name__c);
                            } 
                                
                            if( wrapper.customerId!=null){
                                String customerId15Digit = String.valueOf(wrapper.customerId).substring(0, 15);
                                wrapper.compositeKey = customerId15Digit + '_' + wrapper.emailGroupType;
                                compositeKeyList.add(wrapper.compositeKey); 
                                wrapperList.add(wrapper);             
                            }
                        }
                    }
                }

                System.debug('wrapperList --> '+wrapperList);
                System.debug('compositeKeyList --> '+compositeKeyList);

                //Query Account Email Group to get the list 
                List<Account_Email_Group__c> accountEmailGroupListDB  = [select Id,Consignee__c, Email_Group__c, Email_Group_Type__c, CustomerIdToEmailGroup__c  
                from Account_Email_Group__c where CustomerIdToEmailGroup__c=:compositeKeyList];

                System.debug('accountEmailGroupListDB --> '+accountEmailGroupListDB);

                //Create map of account Email Group based on composite Key
                Map<String,Id> compositeKeyToEmailGroupIdMap = new Map<String,Id>();
                List<Id> emailGroupList = new List<Id>();
                for(Account_Email_Group__c accountEmailGroup : accountEmailGroupListDB){
                    compositeKeyToEmailGroupIdMap.put(accountEmailGroup.CustomerIdToEmailGroup__c,accountEmailGroup.Email_Group__c);
                    emailGroupList.add(accountEmailGroup.Email_Group__c);
                }

                //Get all the contacts related to the email group           
                List<Contact_Email_Group__c> contactEmailGroupListDB = [select Contact__r.Email, Email_Group__c from Contact_Email_Group__c where Email_Group__c=:emailGroupList];
                //Create Map of emailGroup id to contact List
                Map<Id,List<String>> emailGroupIdToEmailsMap = new Map<Id,List<String>>();
                
                for(Contact_Email_Group__c contactEmailGroup : contactEmailGroupListDB){
                    
                    List<String> emailList = emailGroupIdToEmailsMap.get(contactEmailGroup.Email_Group__c);
                    if(emailList == null){
                        emailList = new List<String>();
                    }
                    if(String.isNotBlank(contactEmailGroup.Contact__r.Email)){
                        emailList.add(contactEmailGroup.Contact__r.Email);
                    }                	
                    emailGroupIdToEmailsMap.put(contactEmailGroup.Email_Group__c, emailList);
                    
                }
                
                //Enrich Container Wrapper with email Address
                for(ContainerWrapper wrapper: wrapperList){
                    String compositeKey = wrapper.compositeKey;                
                    //GetEmailGroupId
                    if(String.isNotBlank(compositeKey)){
                        Id emailGroupId = compositeKeyToEmailGroupIdMap.get(compositeKey);
                    
                        if(emailGroupId!=null){
                            List<String> emailList = emailGroupIdToEmailsMap.get(emailGroupId);
                            if(emailList!=null){
                                wrapper.emailIds = emailList;
                            }
                        }
                    }
                }
            
                for(ContainerWrapper wrapper: wrapperList){
                    System.debug('emailwrapper' +JSON.serialize(wrapper) );
                }
            
                sendNotification(wrapperList);
            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService.extractNotificationContainers','Error in ACFS_ContainerService.extractNotificationContainers - '+ex.getMessage(), '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);           
        } 
    } 

        /**
    * @description : Send email Notifications on CES Updates
    * @author : TQDev | 03-05-2023 
    * @param : Trigger.newMap, Trigger.oldMap
    **/
    public static void extractNotificationCES(Map<Id,sObject> mapNewCESRecs,Map<Id,sObject> mapOldCESRecs ){
        try{
            if(Label.SEND_NOTIFICATION_EMAIL == 'YES'){
                Map<String, Set<Id>> notificationMap = new Map<String, Set<Id>>();
                List<String> ntTypeNameList = new List<String>();
                Map<Id,Id> customerIdMap = new Map<Id,Id>();
                List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
                Set<Id> cesIdList = new Set<Id>();

                for(Id cesId : mapNewCESRecs.keySet()){

                    ACFS_Container_Event_Summary__c newCESRec = (ACFS_Container_Event_Summary__c)mapNewCESRecs.get(cesId);
                    ACFS_Container_Event_Summary__c oldCESRec = (ACFS_Container_Event_Summary__c)mapOldCESRecs.get(cesId);

                    // Key Milestone Updates
                    
                    Boolean isMileStoneUpdated = ((newCESRec.Container_collected_from_wharf__c != oldCESRec.Container_collected_from_wharf__c && newCESRec.Container_collected_from_wharf__c != null ) || (newCESRec.Container_At_Delivery_Location__c != oldCESRec.Container_At_Delivery_Location__c && newCESRec.Container_At_Delivery_Location__c != null) || (newCESRec.Collected_from_DL__c	!= oldCESRec.Collected_from_DL__c && newCESRec.Collected_from_DL__c != null)|| (newCESRec.Container_At_MT_Park__c != oldCESRec.Container_At_MT_Park__c && newCESRec.Container_At_MT_Park__c != null));

                    if(isMileStoneUpdated){
                        cesIdList.add(newCESRec.Id);
                    }

                    System.debug('cesIdList --> '+cesIdList);

                }

                Map<Id,ACFS_Container__c> cesMap = new Map<Id,ACFS_Container__c>();
                List<ACFS_Container__c> containerList = [Select id, Customer__c, Container_Event_Summary__c from ACFS_Container__c where Container_Event_Summary__c in: cesIdList];
                
                for(ACFS_Container__c c : containerList){
                    cesMap.put(c.Container_Event_Summary__c, c);
                }

                for(Id cesId : mapNewCESRecs.keySet()){
                    ACFS_Container_Event_Summary__c newCESRec = (ACFS_Container_Event_Summary__c)mapNewCESRecs.get(cesId);
                    ACFS_Container_Event_Summary__c oldCESRec = (ACFS_Container_Event_Summary__c)mapOldCESRecs.get(cesId);

                    //customerIdMap.put(cesId,newCESRec.Customer__c); 
                    
                    ACFS_Container__c container = cesMap.get(cesId);
                    System.debug('container --> '+container);

                    if(newCESRec.Container_collected_from_wharf__c != oldCESRec.Container_collected_from_wharf__c && newCESRec.Container_collected_from_wharf__c != null){

                    if(notificationMap.get('Collected From Wharf Notification') != null){
                        notificationMap.get('Collected From Wharf Notification').add(container.Id);
                    }else{
                        notificationMap.put('Collected From Wharf Notification', new Set<Id>{container.Id});
                    }

                    ContainerWrapper containerWrapper = new ContainerWrapper();
                    containerWrapper.containerId = cesId;
                    containerWrapper.notificationType = 'Collected From Wharf Notification';                
                    containerWrapper.customerId = container.Customer__c;
                    containerWrapperList.add(containerWrapper);	

                    }

                    if(newCESRec.Container_At_Delivery_Location__c != oldCESRec.Container_At_Delivery_Location__c && newCESRec.Container_At_Delivery_Location__c != null){

                        if(notificationMap.get('Container at DL Notification') != null){
                            notificationMap.get('Container at DL Notification').add(container.Id);
                        }else{
                            notificationMap.put('Container at DL Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        containerWrapper.notificationType = 'Container at DL Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	                    
    
                    }
                    
                    if(newCESRec.Collected_from_DL__c != oldCESRec.Collected_from_DL__c && newCESRec.Collected_from_DL__c != null){

                        if(notificationMap.get('Collected From DL Notification') != null){
                            notificationMap.get('Collected From DL Notification').add(container.Id);
                        }else{
                            notificationMap.put('Collected From DL Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        containerWrapper.notificationType = 'Collected From DL Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	
    
                    }

                    if(newCESRec.Container_At_MT_Park__c != oldCESRec.Container_At_MT_Park__c && newCESRec.Container_At_MT_Park__c != null){

                        if(notificationMap.get('Container at MT Park Notification') != null){
                            notificationMap.get('Container at MT Park Notification').add(container.Id);
                        }else{
                            notificationMap.put('Container at MT Park Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        containerWrapper.notificationType = 'Container at MT Park Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	
    
                    }

                }

                for(String notificationType : notificationMap.keySet()){
                    ntTypeNameList.add(notificationType);
                }

                //Get Notification Object 
                List<Notification__c> notificationTypeListFromDB = [select Notification_Type__c, Email_Group_Type__c, Email_Template_Name__c  
                from Notification__c where Active__c = true and Notification_Type__c=:ntTypeNameList];

                System.debug('notificationTypeListFromDB extractNotificationCES --> '+notificationTypeListFromDB);

                //Create Map of Notification Type
                //List<Notification__c> notificationRecords = new List<Notification__c>();
                Map<String,Notification__c> notificationTypeMap = new Map<String,Notification__c>();            
                List<String> emailTemplateList = new List<String>();
                for(Notification__c notification : notificationTypeListFromDB){
                    notificationTypeMap.put(notification.Notification_Type__c,notification);
                    emailTemplateList.add(notification.Email_Template_Name__c);                  
                }
                
                System.debug('notificationTypeMap --> '+notificationTypeMap);
                System.debug('emailTemplateList --> '+emailTemplateList);

                //get email Template ids
                List<EmailTemplate> emailTemplateListFromDB = [select id,Name from EmailTemplate where Name=:emailTemplateList];
                System.debug('emailTemplateListFromDB --> '+emailTemplateListFromDB);
                
                //create map of emailTemplate to Id
                Map<String,Id> emailTemplateToIdMap = new Map<String,Id>();
                for(EmailTemplate emailTemplate: emailTemplateListFromDB){
                    emailTemplateToIdMap.put(emailTemplate.Name,emailTemplate.Id);
                }

                System.debug('emailTemplateToIdMap --> '+emailTemplateToIdMap);

                //Enrich Container Wrapper with email template id and group tyope
                List<String> compositeKeyList = new List<String>();
                List<ContainerWrapper> wrapperList = new List<ContainerWrapper>();
                            
                for(ContainerWrapper wrapper: containerWrapperList){
                    System.debug('wrapper.notificationType --> '+wrapper.notificationType);
                    Notification__c notification = notificationTypeMap.get(wrapper.notificationType);
                    System.debug('notification --> '+notification);
                    if(notification!=null){
                        wrapper.emailGroupType = notification.Email_Group_Type__c;
                        System.debug('notification.Email_Template_Name__c --> '+notification.Email_Template_Name__c);
                        if(String.isNotBlank(notification.Email_Template_Name__c)){
                            wrapper.emailTemplateId = emailTemplateToIdMap.get(notification.Email_Template_Name__c);
                        } 
                        
                        if( wrapper.customerId!=null){
                            String customerId15Digit = String.valueOf(wrapper.customerId).substring(0, 15);
                            wrapper.compositeKey = customerId15Digit + '_' + wrapper.emailGroupType;
                            compositeKeyList.add(wrapper.compositeKey);                       
                        }

                    }
                }

                System.debug('compositeKeyList --> '+compositeKeyList);

                //Query Account Email Group to get the list 
                List<Account_Email_Group__c> accountEmailGroupListDB  = [select Id,Consignee__c, Email_Group__c, Email_Group_Type__c, CustomerIdToEmailGroup__c  
                from Account_Email_Group__c where CustomerIdToEmailGroup__c=:compositeKeyList];

                //Create map of account Email Group based on composite Key
                Map<String,Id> compositeKeyToEmailGroupIdMap = new Map<String,Id>();
                List<Id> emailGroupList = new List<Id>();
                for(Account_Email_Group__c accountEmailGroup : accountEmailGroupListDB){
                    compositeKeyToEmailGroupIdMap.put(accountEmailGroup.CustomerIdToEmailGroup__c,accountEmailGroup.Email_Group__c);
                    emailGroupList.add(accountEmailGroup.Email_Group__c);
                }

                //Get all the contacts related to the email group           
                List<Contact_Email_Group__c> contactEmailGroupListDB = [select Contact__r.Email, Email_Group__c from Contact_Email_Group__c where Email_Group__c=:emailGroupList];
                //Create Map of emailGroup id to contact List
                Map<Id,List<String>> emailGroupIdToEmailsMap = new Map<Id,List<String>>();
                
                for(Contact_Email_Group__c contactEmailGroup : contactEmailGroupListDB){
                    
                    List<String> emailList = emailGroupIdToEmailsMap.get(contactEmailGroup.Email_Group__c);
                    if(emailList == null){
                        emailList = new List<String>();
                    }
                    if(String.isNotBlank(contactEmailGroup.Contact__r.Email)){
                        emailList.add(contactEmailGroup.Contact__r.Email);
                    }                	
                    emailGroupIdToEmailsMap.put(contactEmailGroup.Email_Group__c, emailList);
                    
                }
                
                //Enrich Container Wrapper with email Address
                for(ContainerWrapper wrapper: containerWrapperList){
                    String compositeKey = wrapper.compositeKey;
                    //GetEmailGroupId
                    if(String.isNotBlank(compositeKey)){
                        Id emailGroupId = compositeKeyToEmailGroupIdMap.get(compositeKey);
                    
                        if(emailGroupId!=null){
                            List<String> emailList = emailGroupIdToEmailsMap.get(emailGroupId);
                            if(emailList!=null){
                                wrapper.emailIds = emailList;
                            }
                        }
                    }
                }
            
                System.debug('emailwrapper' +JSON.serialize(containerWrapperList) );
                sendNotification(containerWrapperList);
            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService.extractNotificationCES','Error in ACFS_ContainerService.extractNotificationCES - '+ex.getMessage(), '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);           
        }  
    }
    
    /**
    * @description :  Stop Sending email Notifications on CES Updates
    * @author : TQDev | 03-05-2023 
    * @param : Trigger.newMap, Trigger.oldMap
    **/
    public static void extractNotificationCESForTruckmate(Map<Id,sObject> newRecordsMap,Map<Id,sObject> mapOldCESRecs ){
        Map<Id,sObject> mapNewCESRecs = newRecordsMap.deepClone();
        Map<Id, ACFS_Container__c>  nzContainersToExclude = getNewZealandContainerRecords(mapNewCESRecs.values());
        for(Id cesId : mapNewCESRecs.keySet()){
	      ACFS_Container_Event_Summary__c newCESRec = (ACFS_Container_Event_Summary__c)mapNewCESRecs.get(cesId);
          if (nzContainersToExclude.containsKey(newCESRec.Container__c)) {
              mapNewCESRecs.remove(cesId);
          }

        }

        try{
            if(Label.SEND_NOTIFICATION_EMAIL == 'YES'){

                
                Map<String, Set<Id>> notificationMap = new Map<String, Set<Id>>();
                List<String> ntTypeNameList = new List<String>();
                Map<Id,Id> customerIdMap = new Map<Id,Id>();
                List<ContainerWrapper> containerWrapperList = new List<ContainerWrapper>();
                Set<Id> cesIdList = new Set<Id>();

                for(Id cesId : mapNewCESRecs.keySet()){

                    System.debug('cesId --> '+cesId);

                    ACFS_Container_Event_Summary__c newCESRec = (ACFS_Container_Event_Summary__c)mapNewCESRecs.get(cesId);
                    ACFS_Container_Event_Summary__c oldCESRec = (ACFS_Container_Event_Summary__c)mapOldCESRecs.get(cesId);

                    System.debug('newCESRec.Container_collected_from_wharf__c --> '+newCESRec.Container_collected_from_wharf__c);
                    System.debug('oldCESRec.Container_collected_from_wharf__c --> '+oldCESRec.Container_collected_from_wharf__c);

                    // Key  Updates
                    Boolean isMileStoneUpdated = ((newCESRec.Container_collected_from_wharf__c != oldCESRec.Container_collected_from_wharf__c && newCESRec.Container_collected_from_wharf__c != null ) || (newCESRec.Container_At_Delivery_Location__c != oldCESRec.Container_At_Delivery_Location__c && newCESRec.Container_At_Delivery_Location__c != null) || (newCESRec.Collected_from_DL__c	!= oldCESRec.Collected_from_DL__c && newCESRec.Collected_from_DL__c != null)|| (newCESRec.Container_At_MT_Park__c != oldCESRec.Container_At_MT_Park__c && newCESRec.Container_At_MT_Park__c != null));

                    if(isMileStoneUpdated){
                        cesIdList.add(newCESRec.Id);
                    }

                    System.debug('cesIdList --> '+cesIdList);

                }

                Map<Id,ACFS_Container__c> cesMap = new Map<Id,ACFS_Container__c>();
                List<ACFS_Container__c> containerList = [Select id, Customer__c, Container_Event_Summary__c from ACFS_Container__c where Container_Event_Summary__c in: cesIdList];
                
                System.debug('cesIdList --> '+cesIdList);

                for(ACFS_Container__c c : containerList){
                    cesMap.put(c.Container_Event_Summary__c, c);
                }

                System.debug('cesMap --> '+cesMap);

                for(Id cesId : mapNewCESRecs.keySet()){
                    ACFS_Container_Event_Summary__c newCESRec = (ACFS_Container_Event_Summary__c)mapNewCESRecs.get(cesId);
                    ACFS_Container_Event_Summary__c oldCESRec = (ACFS_Container_Event_Summary__c)mapOldCESRecs.get(cesId);

                    //customerIdMap.put(cesId,newCESRec.Customer__c); 
                    System.debug('cesMap --> '+cesMap);
                    System.debug('cesId --> '+cesId);
                    ACFS_Container__c container = cesMap.get(cesId);
                    System.debug('container --> '+container);

                    if(newCESRec.Container_collected_from_wharf__c != oldCESRec.Container_collected_from_wharf__c && newCESRec.Container_collected_from_wharf__c != null){

                    if(notificationMap.get('Collected From Wharf Notification') != null){
                        notificationMap.get('Collected From Wharf Notification').add(container.Id);
                    }else{
                        notificationMap.put('Collected From Wharf Notification', new Set<Id>{container.Id});
                    }

                    ContainerWrapper containerWrapper = new ContainerWrapper();
                    containerWrapper.containerId = cesId;
                    containerWrapper.notificationType = 'Collected From Wharf Notification';                
                    containerWrapper.customerId = container.Customer__c;
                    containerWrapperList.add(containerWrapper);	

                    }

                    if(newCESRec.Container_At_Delivery_Location__c != oldCESRec.Container_At_Delivery_Location__c && newCESRec.Container_At_Delivery_Location__c != null){

                        if(notificationMap.get('Container at DL Notification') != null){
                            notificationMap.get('Container at DL Notification').add(container.Id);
                        }else{
                            notificationMap.put('Container at DL Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        containerWrapper.notificationType = 'Container at DL Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	                    
    
                    }

                    if(newCESRec.Collected_from_DL__c != oldCESRec.Collected_from_DL__c && newCESRec.Collected_from_DL__c != null){

                        if(notificationMap.get('Collected From DL Notification') != null){
                            notificationMap.get('Collected From DL Notification').add(container.Id);
                        }else{
                            notificationMap.put('Collected From DL Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        System.debug('DLLLLLcesId --> '+cesId);

                        containerWrapper.notificationType = 'Collected From DL Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	
    
                    }

                    if(newCESRec.Container_At_MT_Park__c != oldCESRec.Container_At_MT_Park__c && newCESRec.Container_At_MT_Park__c != null){

                        if(notificationMap.get('Container at MT Park Notification') != null){
                            notificationMap.get('Container at MT Park Notification').add(container.Id);
                        }else{
                            notificationMap.put('Container at MT Park Notification', new Set<Id>{container.Id});
                        }
    
                        ContainerWrapper containerWrapper = new ContainerWrapper();
                        containerWrapper.containerId = cesId;
                        containerWrapper.notificationType = 'Container at MT Park Notification';                
                        containerWrapper.customerId = container.Customer__c;
                        containerWrapperList.add(containerWrapper);	
    
                    }

                }

                System.debug('notificationMap --> '+notificationMap);

                for(String notificationType : notificationMap.keySet()){
                    ntTypeNameList.add(notificationType);
                }

                System.debug('ntTypeNameList --> '+ntTypeNameList);

                //Get Notification Object 
                List<Notification__c> notificationTypeListFromDB = [select Notification_Type__c, Email_Group_Type__c, Email_Template_Name__c  
                from Notification__c where Active__c = true and Notification_Type__c=:ntTypeNameList];

                System.debug('notificationTypeListFromDB extractNotificationCESForTruckmate --> '+notificationTypeListFromDB);

                //Create Map of Notification Type
                //List<Notification__c> notificationRecords = new List<Notification__c>();
                Map<String,Notification__c> notificationTypeMap = new Map<String,Notification__c>();            
                List<String> emailTemplateList = new List<String>();
                for(Notification__c notification : notificationTypeListFromDB){
                    notificationTypeMap.put(notification.Notification_Type__c,notification);
                    emailTemplateList.add(notification.Email_Template_Name__c);                  
                }
                
                System.debug('notificationTypeMap --> '+notificationTypeMap);
                System.debug('emailTemplateList --> '+emailTemplateList);

                //get email Template ids
                List<EmailTemplate> emailTemplateListFromDB = [select id,Name from EmailTemplate where Name=:emailTemplateList];
                System.debug('emailTemplateListFromDB --> '+emailTemplateListFromDB);
                
                //create map of emailTemplate to Id
                Map<String,Id> emailTemplateToIdMap = new Map<String,Id>();
                for(EmailTemplate emailTemplate: emailTemplateListFromDB){
                    emailTemplateToIdMap.put(emailTemplate.Name,emailTemplate.Id);
                }

                System.debug('emailTemplateToIdMap --> '+emailTemplateToIdMap);

                //Enrich Container Wrapper with email template id and group tyope
                List<String> compositeKeyList = new List<String>();
                List<ContainerWrapper> wrapperList = new List<ContainerWrapper>();
                            
                for(ContainerWrapper wrapper: containerWrapperList){
                    System.debug('wrapper.notificationType --> '+wrapper.notificationType);
                    Notification__c notification = notificationTypeMap.get(wrapper.notificationType);
                    System.debug('notification --> '+notification);
                    if(notification!=null){
                        wrapper.emailGroupType = notification.Email_Group_Type__c;
                        System.debug('notification.Email_Template_Name__c --> '+notification.Email_Template_Name__c);
                        if(String.isNotBlank(notification.Email_Template_Name__c)){
                            wrapper.emailTemplateId = emailTemplateToIdMap.get(notification.Email_Template_Name__c);
                        } 
                        
                        if( wrapper.customerId!=null){
                            String customerId15Digit = String.valueOf(wrapper.customerId).substring(0, 15);
                            wrapper.compositeKey = customerId15Digit + '_' + wrapper.emailGroupType;
                            compositeKeyList.add(wrapper.compositeKey);                       
                        }

                    }
                }

                System.debug('compositeKeyList --> '+compositeKeyList);

                //Query Account Email Group to get the list 
                List<Account_Email_Group__c> accountEmailGroupListDB  = [select Id,Consignee__c, Email_Group__c, Email_Group_Type__c, CustomerIdToEmailGroup__c  
                from Account_Email_Group__c where CustomerIdToEmailGroup__c=:compositeKeyList];

                //Create map of account Email Group based on composite Key
                Map<String,Id> compositeKeyToEmailGroupIdMap = new Map<String,Id>();
                List<Id> emailGroupList = new List<Id>();
                for(Account_Email_Group__c accountEmailGroup : accountEmailGroupListDB){
                    compositeKeyToEmailGroupIdMap.put(accountEmailGroup.CustomerIdToEmailGroup__c,accountEmailGroup.Email_Group__c);
                    emailGroupList.add(accountEmailGroup.Email_Group__c);
                }

                //Get all the contacts related to the email group           
                List<Contact_Email_Group__c> contactEmailGroupListDB = [select Contact__r.Email, Email_Group__c from Contact_Email_Group__c where Email_Group__c=:emailGroupList];
                //Create Map of emailGroup id to contact List
                Map<Id,List<String>> emailGroupIdToEmailsMap = new Map<Id,List<String>>();
                
                for(Contact_Email_Group__c contactEmailGroup : contactEmailGroupListDB){
                    
                    List<String> emailList = emailGroupIdToEmailsMap.get(contactEmailGroup.Email_Group__c);
                    if(emailList == null){
                        emailList = new List<String>();
                    }
                    if(String.isNotBlank(contactEmailGroup.Contact__r.Email)){
                        emailList.add(contactEmailGroup.Contact__r.Email);
                    }                	
                    emailGroupIdToEmailsMap.put(contactEmailGroup.Email_Group__c, emailList);
                    
                }
                
                //Enrich Container Wrapper with email Address
                for(ContainerWrapper wrapper: containerWrapperList){
                    String compositeKey = wrapper.compositeKey;
                    //GetEmailGroupId
                    if(String.isNotBlank(compositeKey)){
                        Id emailGroupId = compositeKeyToEmailGroupIdMap.get(compositeKey);
                    
                        if(emailGroupId!=null){
                            List<String> emailList = emailGroupIdToEmailsMap.get(emailGroupId);
                            if(emailList!=null){
                                wrapper.emailIds = emailList;
                            }
                        }
                    }
                }
            
                System.debug('emailwrapper' +JSON.serialize(containerWrapperList) );
                sendNotification(containerWrapperList);
            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, 'ACFS_ContainerService.extractNotificationCESForTruckmate','Error in ACFS_ContainerService.extractNotificationCES - '+ex.getMessage(), '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);           
        } 
    } 
    
    public static void sendNotification(List<ContainerWrapper> containerWrapperList){

       Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
	  OrgWideEmailAddress orgWideEmailAddress = [SELECT Id FROM OrgWideEmailAddress WHERE Address =: 'donotreply@auscfs.com' Limit 1];

        for(ContainerWrapper wrapper : containerWrapperList){
            if(wrapper.emailIds!=null && !wrapper.emailIds.isEmpty() && wrapper.emailTemplateId != null){
                Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(wrapper.emailTemplateId, null, wrapper.containerId);
                email.setTargetObjectId(null);
                email.setSubject(email.getSubject());
                email.sethtmlBody(email.gethtmlBody());
                email.saveAsActivity = false;
                email.toAddresses =  wrapper.emailIds; 
                // Specify the address used when the recipients reply to the email. 
                //mail.setReplyTo('donotreply@auscfs.com');
                //Set Org Wide Email Address Id
				email.setOrgWideEmailAddressId(orgWideEmailAddress.Id);                
                messages.add(email);               
            }

        }                
                
        if(!messages.isEmpty())  {
            Messaging.SendEmailResult[] results =   Messaging.sendEmail(messages);
            if (results[0].success)
            {
                System.debug('The email was sent successfully.');
            }
            else
            {
                System.debug('The email failed to send: ' + results[0].errors[0].message);
            }
        } 
    }    

    public static Datetime getBusinessDate(Datetime dateTimeValue, Integer prevOrnextBD, Integer noOfDays, Set<Date> publicHolidayList){

        Integer nbDaysAdded = 0;
        Boolean isPublicHoliday;
        Boolean isHoldidayOrWeekend; 

        do{ 
            dateTimeValue = dateTimeValue.addDays(prevOrnextBD); 
            isPublicHoliday = publicHolidayList.contains(dateTimeValue.date()); 
            isHoldidayOrWeekend = (isPublicHoliday || ((dateTimeValue.format('EEEEE') == 'Saturday' || dateTimeValue.format('EEEE') == 'Sunday') == true));
            if(!isHoldidayOrWeekend){
                nbDaysAdded++;
            }
                
        }while (nbDaysAdded < noOfDays);

        return dateTimeValue;
    }

    public static Integer getDehireDays(ACFS_Container__c container, Set<Date> publicHolidayList){

        DateTime startDate;
        DateTime endDate;
        Integer noOfDays = 0;
        Boolean isHoliday;

        Date calculatedCollectionDate = container.Collection_Request_Received__c != null ? container.Collection_Request_Received__c.date() : (container.Collected_from_Delivery_Location__c != null ? 
        container.Collected_from_Delivery_Location__c.date() : null);

        if(System.TODAY() < calculatedCollectionDate){

            startDate = System.TODAY();
            endDate = calculatedCollectionDate;

        }else{
            startDate = calculatedCollectionDate;
            endDate = System.TODAY();
        }

        if(calculatedCollectionDate != null ){

        while (startDate.date() <= endDate.date()){ 

            System.debug('startDate --> '+startDate);
            isHoliday = publicHolidayList.contains(startDate.date());
                    
            if(!isHoliday && !(startDate.format('EEEEE') == 'Saturday' || startDate.format('EEEE') == 'Sunday')){
                noOfDays = noOfDays+1;
            }
            startDate = startDate +1;
            
            System.debug('noOfDays --> '+noOfDays);
            System.debug('endDate --> '+endDate);
            }
        }
        

        return noOfDays;

    }

    public static void populateShippingLine(List<ACFS_Container__c> containers , Map<Id,ACFS_Container__c> oldMap ) {

         Set<String> customerCodes = new Set<String>();

         // Step 1: Gather all non-empty customer codes from Containers
         for (ACFS_Container__c con : containers) {

            if( 
                con.Integration_Sender__c =='PCZ' // 1st condition
                && (
                    (oldMap != null  // 2nd condition - works for update
                      && String.isNotBlank(con.Shipping_Lines_Customer_Supplied__c) 
                      && oldMap.get(con.id).Shipping_Lines_Customer_Supplied__c != con.Shipping_Lines_Customer_Supplied__c
                    ) 
                    || 
                    (oldMap == null //3rd condition - works for insert
                      && String.isNotBlank(con.Shipping_Lines_Customer_Supplied__c)
                    )
                )
               ){
                customerCodes.add(con.Shipping_Lines_Customer_Supplied__c.trim());
               }

         }
 
 
         // Step 2: Query all matching Shipping Lines
         Map<String, Id> codeToShippingLineIdMap = new Map<String, Id>();
         for (ACFS_Standard_Shipping_Line__c shippingLine : [
             SELECT Id, Customer_Code__c
             FROM ACFS_Standard_Shipping_Line__c
             WHERE Customer_Code__c IN :customerCodes
         ]) {
             codeToShippingLineIdMap.put(shippingLine.Customer_Code__c.trim(), shippingLine.Id);
         }
 
         // Step 3: Loop through containers and assign matching Shipping Line ID
         for (ACFS_Container__c con : containers) {
             String code = con.Shipping_Lines_Customer_Supplied__c != null
                         ? con.Shipping_Lines_Customer_Supplied__c.trim()
                         : null;


         Boolean isInsert = oldMap == null;
         Boolean customerCodeChanged = oldMap != null &&
                             oldMap.containsKey(con.Id) &&
                             oldMap.get(con.Id).Shipping_Lines_Customer_Supplied__c != con.Shipping_Lines_Customer_Supplied__c;

         if ((isInsert || customerCodeChanged) &&  con.Integration_Sender__c =='PCZ'){
            if (String.isNotBlank(code)) {
                if (codeToShippingLineIdMap.containsKey(code)) {
                    // Valid code found → set the shipping line
                    con.Standard_Shipping_Line__c = codeToShippingLineIdMap.get(code);
                } else {
                    // Code is provided but no match → clear the shipping line
                    con.Standard_Shipping_Line__c = null;
                }
            } else {
                // Code was cleared by user → clear the shipping line
                con.Standard_Shipping_Line__c = null;
            }
       }
     }
 }
    public class ContainerWrapper{
        public Id containerId;
        public String notificationType;
        public Id emailTemplateId;
        public String emailGroupType;
        public String compositeKey;
        public Id customerId;
        public List<String> emailIds;
        
    }

}