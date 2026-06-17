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
**/
public class ACFS_VesselScheduleService {
    /**
* @description : Generate unique Comtrac Reference Id
* @author : TQDev | 11-27-2020 
* @param : Trigger.new list
**/
    public static void updateVesselScheduleName(List<Vessel_Schedule__c> vesselSchedules){
        for(Vessel_Schedule__c vesselSchedule : vesselSchedules){
            
            try{
                vesselSchedule.Name = vesselSchedule.Vessel_Schedule_Name_ACFS__c;                    
            }Catch(Exception exp){
                
            }           
            
        }
    }
    
    public static boolean linkVesselSchedule(List<ACFS_Container__c> scope){
        boolean success = true;
        List<ACFS_Container__c> containersToUpdate = processVesselSchedule(scope);
        containersToUpdate = linkWharf(containersToUpdate,false);
        system.debug('containersToUpdate>>>>>>>>>>>>>'+containersToUpdate);
        try{
            if(!containersToUpdate.isEmpty()){
                Database.update(containersToUpdate,false);
            }  
            
        }Catch(Exception ex){
            success = false;
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex,'ACFS_VesselScheduleService', 'execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);     
        }
        return success;
    }
    
    public static List<ACFS_Container__c> processVesselSchedule( List<ACFS_Container__c> scope ){
        
        List<String> identifierList = new List<String>();
        List<ACFS_Container__c> containersToUpdate = new List<ACFS_Container__c>();
        Map<String,Id> vesselScheduleMap = new Map<String,Id>();
        
        
        for(ACFS_Container__c container : scope){
            if (String.isNotBlank(container.Vessel_Schedule_Identifier__c)) {
                 identifierList.add(container.Vessel_Schedule_Identifier__c);
           }
           
        }
        if (identifierList.isEmpty()) {
        return containersToUpdate;
        }
        
        System.debug('@ vs scope'+JSON.serialize(scope));
        System.debug('@ vs identifierList'+JSON.serialize(identifierList));
        
        if(!identifierList.isEmpty()){        
            List<Vessel_Schedule__c> vesselScheduleList = [select id,Identifier__c,Export_Identifier__c from Vessel_Schedule__c 
                                                           where (Identifier__c=:identifierList or Export_Identifier__c=:identifierList) ];
            System.debug('@ vs identifierList'+JSON.serialize(identifierList));
            System.debug('@ vs vesselScheduleList'+JSON.serialize(vesselScheduleList));
            
            if(!vesselScheduleList.isEmpty()){
                
                for(Vessel_Schedule__c vesselSchedule : vesselScheduleList){
                    
                    vesselScheduleMap.put(vesselSchedule.Identifier__c,vesselSchedule.Id); 
                    vesselScheduleMap.put(vesselSchedule.Export_Identifier__c,vesselSchedule.Id); 
                    
                } // end of for(Vessel_Schedule__c vesselSchedule : vesselScheduleList){
                
                System.debug('@ vs map'+JSON.serialize(vesselScheduleMap));
                System.debug('@ scope'+JSON.serialize(scope));
                
                for(ACFS_Container__c container : scope){
                    // both import and export are handled so commenting the below line
                    // if(container.Job_Type__c == 'Import'){ // AP-921 - Trigger only for Import Containers
                    Id vesselScheduleId = vesselScheduleMap.get(container.Vessel_Schedule_Identifier__c);
                    container.Vessel_Schedule__c = vesselScheduleId;
                    container.Vessel_Schedule_Status__c = (vesselScheduleId!=null)?'Linked':'None Identified';
                    container.Vessel_Schedule_Processed__c = DateTime.now();
                    containersToUpdate.add(container);
                    //  } end of if(container.Job_Type__c == 'Import'){ // AP-921 - Trigger only for Import Containers
                } // end of  for(ACFS_Container__c container : scope){
                
            }// end of if(!vesselScheduleList.isEmpty()){
            
        } // end of if(!identifierList.isEmpty()){ 
        
        return containersToUpdate;
    }
    
    public static List<ACFS_Container__c> linkWharf(List<ACFS_Container__c> containersToUpdate,boolean sendWharfListOnly){
        
        Map<id,id> containerToVesselScheduleIDMap = new  Map<id,id>();
        Set<Id> vesselScheduleIdSet = new Set<Id>();
        List<ACFS_Container__c> containersWharfsToUpdate = new List<ACFS_Container__c>();
        
        if(!containersToUpdate.isEmpty()){    
            
            for(ACFS_Container__c container : containersToUpdate){
                Id vesselScheduleId = container.Vessel_Schedule__c;
                if(vesselScheduleId!=null){
                    containerToVesselScheduleIDMap.put(container.id,vesselScheduleId);
                    vesselScheduleIdSet.add(vesselScheduleId);
                }  
            }
            
            Map<Id,ACFS_Container__c> mapOfContainerToUpdate = new Map<Id,ACFS_Container__c>(containersToUpdate);
            
            if(containerToVesselScheduleIDMap.size()>0){ //1 containerToVesselScheduleIDMap Start
                
                
                
                //Get Vessel Schedule List
                List<Id> vsList = new List<Id>(vesselScheduleIdSet);
                Map<Id,String> acfsCodeToVSIdMap = new Map<Id,String>();
                //Create Map of vessel schedule id to acfs code
                for(Vessel_Schedule__c vesselSchedule : [select id,ACFS_Code__c from Vessel_Schedule__c where ACFS_Code__c !=null and id=:vsList]){
                    acfsCodeToVSIdMap.put(vesselSchedule.id,vesselSchedule.ACFS_Code__c);
                }
                
                //Get Wharf Location  
                if(acfsCodeToVSIdMap.size()>0){ //2 acfsCodeToVSIdMap start 
                    Map<String,Id> ccCodeToIdMap = new Map<String,Id>();
                    //Create Map of cc external Code to location id(wharf)
                    for(ACFS_Location__c location : [select id,CC_External_Code__c from ACFS_Location__c where Location_Type__c ='Wharf' and CC_External_Code__c=:acfsCodeToVSIdMap.values()]){
                        ccCodeToIdMap.put(location.CC_External_Code__c, location.id);
                    }   
                    
                    //loop over container list
                    for(Id containerId : containerToVesselScheduleIDMap.keyset() ){ // 3. 'for(Id containerId' Start
                        if(containerId!=null){
                            //Get Vessel Schedule ID
                            Id vesselScheduleId =containerToVesselScheduleIDMap.get(containerId);
                            //Get ACFS Code from vessel Schedule Map 
                            String acfsCode = acfsCodeToVSIdMap.get(vesselScheduleId);
                            ACFS_Container__c containerWharf = mapOfContainerToUpdate.get(containerId);
                            //If Acfs Code is not blank or empty then check if this exist in ccCodeMap
                            if(String.isNotBlank(acfsCode)){
                                Id wharfId = ccCodeToIdMap.get(acfsCode);
                                
                                //If Wharf Id exist then match it to container
                                
                                if(wharfId!=null){
                                    //ACFS_Container__c containerWharf = mapOfContainerToUpdate.get(containerId);
                                    if(containerWharf!=null){
                                        containerWharf.Wharf__c = wharfId;
                                        containerWharf.Wharf_Status__c = 'Linked';
                                        
                                        //This list is not useful for vessel schedule linking as both vessel schedule and wharf are linked
                                        //but this list is useful if only whars linking method is called
                                        containersWharfsToUpdate.add(containerWharf);
                                    }  
  
                                }
                                
                            }
                          
                        }
                        
                    }// 3. 'for(Id containerId' End
                }//2 acfsCodeToVSIdMap start end
                
            }//1 containerToVesselScheduleIDMap End
            
        }// if(!containersToUpdate.isEmpty()){   
        
        return (sendWharfListOnly)?containersWharfsToUpdate:containersToUpdate;
    }

    /**
    * @description : get business date excluding weekend and holidays 
    * @author : TQDev | 22-08-2023
    * @param : Vessel Schedule records
    **/
    public static void calculateBusinessDay(List<sObject> newItems,Map<Id, SObject> oldItems){

        Map<String,Set<Date>> publicHolidays = new Map<String,Set<Date>>(); 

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

        for(sObject record : newItems){

            Vessel_Schedule__c oldRecord = (Vessel_Schedule__c) oldItems.get((Id)record.get('Id'));

            // currently the fields are hardcoded, but can be moved to metadata or custom labels if the number of fields to convert increase.

            if(record.get('Import_Storage_Start_Date__c') != null && record.get('Vessel_Port__c') != null
               && record.get('Import_Storage_Start_Date__c') != oldRecord.get('Import_Storage_Start_Date__c')){

                System.debug(' We are in here !!');

                boolean isListEmpty = publicHolidays.get((String)record.get('Vessel_Port__c')) == null ;
                Set<Date> publicHolidayList = !isListEmpty ? publicHolidays.get((String)record.get('Vessel_Port__c')) : new Set<Date>();
                publicHolidayList.addAll(publicHolidays.get('National'));

                Datetime dateTimeValue = (Datetime)record.get('Import_Storage_Start_Date__c');

                System.debug(' publicHolidayList --> '+ publicHolidayList);
                System.debug(' dateTimeValue --> '+dateTimeValue);

                dateTimeValue = ACFS_ContainerService.getBusinessDate(dateTimeValue, 1, 1, publicHolidayList);

                System.debug(' dateTimeValue --> '+dateTimeValue);

                record.put('Calculated_Storage_Start_Date__c',dateTimeValue);

            }
        }


    }
    
}