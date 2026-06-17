/**
 * @description       : Metadata service class
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-10-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-30-2020   TQDev   							Initial Version
**/
public class ACFS_MetadataService {

    /**
    * @description : Get ACFS_EventCode_FieldMapping__mdt for event
    * @author :TQDev | 11-30-2020 
    * @param : event developer name 
    **/
    public static ACFS_EventCode_FieldMapping__mdt getEventCodeMapping(String eventName) {
        if(String.isBlank(eventName)) {
            return null;
        }
        List<ACFS_EventCode_FieldMapping__mdt>  eventCodeRecs = [SELECT Id,Event_Code__c , DateTime_Field_API_Name__c ,Movement_Field_API_Name__c  
                                                       FROM ACFS_EventCode_FieldMapping__mdt 
                                                       WHERE DeveloperName  = :eventName 
                                                       LIMIT 1];
        If(eventCodeRecs.size() > 0){
        	return eventCodeRecs[0];  
        }else{
            return null;
        }
        
    }
    
    /**
    * @description : Get ACFS_Container_Location_CMT__mdt for event
    * @author :TQDev | 11-30-2020 
    * @param : eventmovement developer name 
    **/
    public static ACFS_Container_Location_CMT__mdt getMovementCodeMapping(String eventMovementName) {
        if(String.isBlank(eventMovementName)) {
            return null;
        }
        List<ACFS_Container_Location_CMT__mdt>  containerLocationRecs = [SELECT Id,Container_Location__c , Activity_Code__c ,	Movement_Code__c  
                                                       FROM ACFS_Container_Location_CMT__mdt 
                                                       WHERE DeveloperName  = :eventMovementName 
                                                       LIMIT 1];
        If(containerLocationRecs.size()>0){
        	return containerLocationRecs[0]; 
        }else{
            return null;
        }
        
    } 

    /**
    * @description : Get ACFS_Tabulator_Columns__mdt for creating table
    * @author :TQDev | 03-12-2020
    * @param : ObjectApiName whose fields are to be shown
    **/
    public static list<ACFS_Tabulator_Columns__mdt> getTabulatorColumns(String objectAPIName) {
        if(String.isBlank(objectAPIName)) {
            return null;
        }
        return [SELECT Id,DefaultChecked__c,DataType__c,ObjectAPI__c,FieldAPI__c,Display__c,Label,        SortOrder__c 
            FROM ACFS_Tabulator_Columns__mdt 
            WHERE ObjectAPI__c  =: objectAPIName 
            ORDER BY SortOrder__c];
    }
    
    /**
    * @description : Get TimeFields for creating locale specific datetime fileds
    * @author :TQDev | 01-2-2021
    * @param : ObjectApiName whose fields are to be shown
    **/
    public static map<String,TZField__mdt> getTZFieldConfigs(String sObjectName){
        if(string.isBlank(sObjectName)) return null;

        map<String,TZField__mdt> TZfieldsList = new map<String,TZField__mdt>();
        for(TZField__mdt tz: [SELECT Id, Label, DeveloperName, 
                                    Object__r.QualifiedApiName, 
                                    Date_Field__r.QualifiedApiName, 
                                    DateTime_Field__r.QualifiedApiName, 
                                    TextTimeStamp_Field__r.QualifiedApiName, 
                                    Time_Field__r.QualifiedApiName,
                                    TimeZone_Field__r.QualifiedApiName
                              FROM TZField__mdt 
                              WHERE Object__r.QualifiedApiName =: sObjectName
                              LIMIT 10000]){
        	TZfieldsList.put(tz.TextTimeStamp_Field__r.QualifiedApiName,tz);
		}
        return TZfieldsList;
    }
    
    /**
    * @description : Get ACFS_ReportEmailSettings__mdt  for email summary
    * @author :TQDev | 04-07-2021
    **/
    public static ACFS_ReportEmailSettings__mdt[] getAllReportEmailSettings() {
		return [SELECT Id,Label,developerName,reportURL__c,Departments__c,columns__c FROM ACFS_ReportEmailSettings__mdt
                where Departments__c!= null ];
    }
    
    /**
    * @description : Get ACFS_ReportEmailSettings__mdt  for email summary
    * @author :TQDev | 04-07-2021
    **/
    public static ACFS_ReportEmailSettings__mdt getReportEmailSettings(String settingsName) {
        system.debug('@2 inside =settingname '+settingsName);
        system.debug('@2 === inside metadataservice');
        ACFS_ReportEmailSettings__mdt[] a = [SELECT Id,Label,developerName,reportURL__c,Departments__c,columns__c FROM ACFS_ReportEmailSettings__mdt
                WHERE developerName =:settingsName];
                system.debug('@2 === inside metadataservice +a '+a);
        return a.isEmpty()?null:a[0];
    }
}