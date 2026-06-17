/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_VesselScheduleVBSBatchJob
* @group             : 
* @last modified on  : 
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   01-02-2022   TQDev   							Initial Version
0 0 22 * * ? *
**/
public with sharing class ACFS_VesselScheduleVBSService {
    /**
* @description : Update Vessel Schedule
* @author : TQDev | 11-27-2020 
* @param : List of Vessel Schedule [scope]
**/
public static void updateVBSDetails(List<Vessel_Schedule__c> scope){
    try{
        Map<id,Vessel_Schedule__c> vsMapToUpdate = new Map<id,Vessel_Schedule__c>();

        List<String> notBookedStatus = Label.VBS_NOT_BOOKED_STATUS_LIST.split(',');
        notBookedStatus.add('');
        //Get List of No Booked Containers
        AggregateResult[] notBookedResults = [SELECT Vessel_Schedule__c, Job_Type__c, COUNT(Id) total
                                              FROM ACFS_Container__c WHERE Vessel_Schedule__c IN:scope
                                              and VBS_Status__c=:notBookedStatus 
                                              and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                              GROUP BY Vessel_Schedule__c, Job_Type__c];

       

        for (AggregateResult ar : notBookedResults) {
           
            Id vsId = (Id) ar.get('Vessel_Schedule__c');
            String jobType = (String) ar.get('Job_Type__c');
            Decimal total = (Decimal) ar.get('total');
            
            Vessel_Schedule__c vs = vsMapToUpdate.get(vsId);

            if(vs == null) {
                vs = new Vessel_Schedule__c();
                vs.Id = vsId;
            }

            if(String.isNotBlank(jobType) && jobType == 'Export') vs.Total_Export_Not_Slotted__c = total;
            if(String.isNotBlank(jobType) && jobType == 'Import') vs.Total_Import_Not_Slotted__c = total;

            vsMapToUpdate.put(vsId,vs);

        }

        List<String> listOf20Fts = Label.VBS_TYPE_SIZE_20_LIST.split(',');
        //Get list of 20Ft containers
        AggregateResult[] twentyFTResults = [SELECT Vessel_Schedule__c, Job_Type__c, COUNT(Id) total
                                             FROM ACFS_Container__c WHERE Vessel_Schedule__c IN:scope
                                             and Type_Size__c=:listOf20Fts 
                                             and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                             GROUP BY Vessel_Schedule__c, Job_Type__c];

        for (AggregateResult ar : twentyFTResults) {
           
            Id vsId = (Id) ar.get('Vessel_Schedule__c');
            String jobType = (String) ar.get('Job_Type__c');
            Decimal total = (Decimal) ar.get('total');
            
            Vessel_Schedule__c vs = vsMapToUpdate.get(vsId);

            if(vs == null){
                vs = new Vessel_Schedule__c();
                vs.Id = vsId;
            } 

            if(String.isNotBlank(jobType) && jobType == 'Export'){
                vs.Total_Export_20FT__c = total;               
            } 
            if(String.isNotBlank(jobType) && jobType == 'Import'){
                vs.Total_Import_20FT__c = total;              
            } 

            vsMapToUpdate.put(vsId,vs);

        }

        List<String> listOf40Fts = Label.VBS_TYPE_SIZE_40_LIST.split(','); 
        //Get list of 40Ft containers
        AggregateResult[] fortyFTResults = [SELECT Vessel_Schedule__c, Job_Type__c, COUNT(Id) total
                                             FROM ACFS_Container__c WHERE Vessel_Schedule__c IN:scope
                                             and Type_Size__c=:listOf40Fts 
                                             and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                             GROUP BY Vessel_Schedule__c, Job_Type__c];

        for (AggregateResult ar : fortyFTResults) {
           
            Id vsId = (Id) ar.get('Vessel_Schedule__c');
            String jobType = (String) ar.get('Job_Type__c');
            Decimal total = (Decimal) ar.get('total');
            
            Vessel_Schedule__c vs = vsMapToUpdate.get(vsId);

            if(vs == null) {
                vs = new Vessel_Schedule__c();
                vs.Id = vsId;
            }

            if(String.isNotBlank(jobType) && jobType == 'Export'){
                vs.Total_Export_40FT__c = total;               
            } 

            if(String.isNotBlank(jobType) && jobType == 'Import'){
                vs.Total_Import_40FT__c = total;              
            } 

            vsMapToUpdate.put(vsId,vs);

        }
        
  // Find the Total
          AggregateResult[] totalContainers = [SELECT Vessel_Schedule__c, Job_Type__c, COUNT(Id) total
                                              FROM ACFS_Container__c WHERE Vessel_Schedule__c IN:scope                                              
                                              and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                              GROUP BY Vessel_Schedule__c, Job_Type__c];

       

        for (AggregateResult ar : totalContainers) {
           
            Id vsId = (Id) ar.get('Vessel_Schedule__c');
            String jobType = (String) ar.get('Job_Type__c');
            Decimal total = (Decimal) ar.get('total');
            
            Vessel_Schedule__c vs = vsMapToUpdate.get(vsId);

            if(vs == null) {
                vs = new Vessel_Schedule__c();
                vs.Id = vsId;
            }

            if(String.isNotBlank(jobType) && jobType == 'Export') vs.Total_Export_Containers__c = total;
            if(String.isNotBlank(jobType) && jobType == 'Import') vs.Total_Import_Containers__c = total;

            vsMapToUpdate.put(vsId,vs);

        }

        List<Vessel_Schedule__c> vsListToUpdate = vsMapToUpdate.values();
        //Create new List to Update                                                          
        List<Vessel_Schedule__c> vsNewListToUpdate = new List<Vessel_Schedule__c>();

        if(!vsListToUpdate.isEmpty()){
           //Get Map of existing Vessel Schedules
            Map<Id,Vessel_Schedule__c> existingVSMap = new Map<Id,Vessel_Schedule__c>([SELECT Id,Name, Total_Export_Not_Slotted__c, Total_Import_Not_Slotted__c,
                                                                   Total_Export_20FT__c, Total_Export_Containers__c,
                                                                   Total_Import_20FT__c, Total_Import_Containers__c,
                                                                   Total_Export_40FT__c, Total_Import_40FT__c from Vessel_Schedule__c
                                                                   WHERE Id IN : vsMapToUpdate.keyset()]);

         //Loop to existing Map and compare it with new map

         for(Id vesId: vsMapToUpdate.keyset()){

            Vessel_Schedule__c oldVS = existingVSMap.get(vesId);
            Vessel_Schedule__c newVS = vsMapToUpdate.get(vesId);

            if( oldVS!=null && newVS!=null ){

                boolean toalNSExportDifferent = (oldVS.Total_Export_Not_Slotted__c != null && newVS.Total_Export_Not_Slotted__c != null )?
                                                (oldVS.Total_Export_Not_Slotted__c != newVS.Total_Export_Not_Slotted__c ?true:false): true;
                boolean totalNSImportDifferent = (oldVS.Total_Import_Not_Slotted__c != null && newVS.Total_Import_Not_Slotted__c != null )?
                                                 (oldVS.Total_Import_Not_Slotted__c != newVS.Total_Import_Not_Slotted__c ?true:false): true;
                boolean totalImport40FtDifferent = (oldVS.Total_Import_40FT__c != null && newVS.Total_Import_40FT__c != null )?
                                                   (oldVS.Total_Import_40FT__c != newVS.Total_Import_40FT__c ?true:false): true;
                boolean totalExport40FtDifferent = (oldVS.Total_Export_40FT__c != null && newVS.Total_Export_40FT__c != null )?
                                                   (oldVS.Total_Export_40FT__c != newVS.Total_Export_40FT__c ?true:false): true;
                boolean totalImport20FtDifferent =(oldVS.Total_Import_20FT__c != null && newVS.Total_Import_20FT__c != null )?
                                                  (oldVS.Total_Import_20FT__c != newVS.Total_Import_20FT__c ?true:false): true;
                boolean totalExport20FtDifferent = (oldVS.Total_Export_20FT__c != null && newVS.Total_Export_20FT__c != null )?
                                                   (oldVS.Total_Export_20FT__c != newVS.Total_Export_20FT__c ?true:false): true;
                
                boolean updateNeeded =  (toalNSExportDifferent || totalNSImportDifferent || 
                                        totalImport40FtDifferent || totalExport40FtDifferent ||
                                        totalImport20FtDifferent || totalExport20FtDifferent);

               // htmlBody += '<tr><td>' + oldVS.Id + '</td><td>' + oldVS.Name + '</td><td>' + updateNeeded + '</td></tr>';
                //Add to new List only if any one of the matrics is different
                if( updateNeeded ){
                    vsNewListToUpdate.add(newVS);
                }
            }
         }

         //Update new list containing change in values
         if(!vsListToUpdate.isEmpty()){
            Database.update(vsNewListToUpdate,false);
         }
           
        }
            
        }Catch(Exception exp){
             System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_ContainerAutoSubmissionBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog); 
        }

}

}