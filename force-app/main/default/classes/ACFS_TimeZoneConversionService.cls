/**
 * @description       : Class to facilatate the conversion of container's and location timezone , 
 *                      split to date and time fields.
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 02-18-2021
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-13-2020   TQDev   Initial Version
**/
public without sharing class ACFS_TimeZoneConversionService {
    
    private static map<String,TZField__mdt> fieldConfigs;

    public static map<String,TZField__mdt> getTZFieldConfigs(String sObjectName){
        if(fieldConfigs?.values().get(0).Object__r.QualifiedApiName != sObjectName){
            fieldConfigs = ACFS_MetadataService.getTZFieldConfigs(sObjectName);
        }
        return fieldConfigs;
    }

	/**
    * @description : update timestamps to gmt , so that time is shown in user locale 
    * @author : TQDev | 12-02-2021 
    * @param : Container records
    **/
    public static void updateTimeStampFields(List<sObject> newItems,Map<Id, SObject> oldItems){
        for(sObject record : newItems){
            record = populateTimeStamps(record,record.get('Id') == null ? null :oldItems.get((Id)record.get('Id')));
        }
    }
    
    /**
    * @description : update datetime text field to datetime and split the fields
    * @author : TQDev | 1-2-2021 
    * @param : sobject
    **/
    public static sObject populateTimeStamps(sObject record,sObject oldRecord){
        try{
            //get object api name
            String sObjectName = String.valueOf(record.getSobjectType());	
            map<String,TZField__mdt> TZFieldConfigs=  getTZFieldConfigs(sObjectName);
            // get date time field configs
            if(TZFieldConfigs == null) return record;
            
            //get text fields
            list<String> textFields = ACFS_Utilities.getFieldsByType(sObjectName,'STRING');

            list<String> timeStampTextFields = new list<String>();
            // get populated Fields of the record
            for(string textField : record.getPopulatedFieldsAsMap().keyset()){
                //Get Config
                TZField__mdt tzConfig = TZFieldConfigs.get(textField);
                boolean hasConfigRecord = textFields.contains(textField.toLowerCase()) && TZFieldConfigs.containsKey(textField);
                
                if(!hasConfigRecord) continue; //skip unrelated fields
                
                String newValue = (String) record.get(textField);
                String oldValue = (oldRecord != null) ? (String) oldRecord.get(textField) : null;
                if(newValue == oldValue) continue; //process only when textField is changed
                
                String recordTZ = (String) record.get(tzConfig.TimeZone_Field__r.QualifiedApiName);
                if(String.isBlank(recordTZ)) continue; //process only when timestamp is present

                timeStampTextFields.add(textField);
            }

            /*
            AP-1679
            Reset Date / DateTime and Time fields to null if Text field is Blank
            */

            if(!String.isBlank(Label.RESET_DATETIME_FIELDS)){
                List<String> dtFields = Label.RESET_DATETIME_FIELDS.split(',');

                for (String fieldName : dtFields) {   

                    TZField__mdt config = TZFieldConfigs.get(fieldName);
    
                    if(config != null ){
                        
                        String textField = (String) record.get(fieldName);          
                        String dateField = null;
                        if(config.Date_Field__c != null){
                        dateField = String.valueOf((Date) record.get(config.Date_Field__r.QualifiedApiName));
                        } 
        
                        String dateTimeField = null;
                        if(config.DateTime_Field__c != null){
                            dateTimeField = String.valueOf((DateTime) record.get(config.DateTime_Field__r.QualifiedApiName));
                        }
        
                        String timeField = null;
                        if(config.Time_Field__c != null){
                            timeField = String.valueOf((Time) record.get(config.Time_Field__r.QualifiedApiName));
                        }
        
                        if(String.isBlank(textField) && (!String.isBlank(dateField) || !String.isBlank(dateTimeField) || !String.isBlank(timeField))){
                            if(config.DateTime_Field__r.QualifiedApiName!=null) record.put(config.DateTime_Field__r.QualifiedApiName,null);                                
                            if(config.Date_Field__r.QualifiedApiName!=null)record.put(config.Date_Field__r.QualifiedApiName,null);
                            if(config.Time_Field__r.QualifiedApiName!=null)record.put(config.Time_Field__r.QualifiedApiName,null);
                        }
                    }                    
                }
            }

            /***END AP-1679 *****/

            if(timeStampTextFields.isEmpty()) return record; // No text field / timestamp / config  changes

            for(String textField : timeStampTextFields){

                //if(textField.contains('Delivery_Request_Received')){
                    System.debug('******////****** '+textField);
                //}

                try{
                    TZField__mdt tzConfig = TZFieldConfigs.get(textField);
                    String dateTimeInText = (String) record.get(textField);
                    String recordTZ = (String) record.get(tzConfig.TimeZone_Field__r.QualifiedApiName);
                    Timezone tz = Timezone.getTimeZone(recordTZ);
                
                    System.debug(' **** Inside **** ACFS_TimeZoneConversionService');
                    System.debug(' **** dateTimeInText **** '+dateTimeInText);                    

                    //input: 2021-01-13T15:00:00.000+1000
                    //output: 2021-01-13 15:00:00.000
                    DateTime srcDateTime = Datetime.valueOfGMT(dateTimeInText.substringBefore('.').replace('T',' '));
                    System.debug(' **** srcDateTime 000 **** '+srcDateTime);  
                    Integer offsetMinutes = tz.getOffset(srcDateTime)/(1000*60); //in minutes
                    //Convert to GMT for storage
                    DateTime  gmtDateTime= srcDateTime.addMinutes((offsetMinutes>0) ?-Math.abs(offsetMinutes): +Math.abs(offsetMinutes));

                    System.debug(' **** gmtDateTime **** '+gmtDateTime);  
                    System.debug(' **** tzConfig.DateTime_Field__r.QualifiedApiName **** '+tzConfig.DateTime_Field__r.QualifiedApiName);   

                    if(tzConfig.DateTime_Field__r.QualifiedApiName!=null) record.put(tzConfig.DateTime_Field__r.QualifiedApiName,gmtDateTime);
                
                    //yyyy-MM-dd HH:mm:ss
                    DateTime localDateTime = Datetime.valueOf(dateTimeInText.substringBefore('.').replace('T',' '));
                                
                    if(tzConfig.Date_Field__r.QualifiedApiName!=null)record.put(tzConfig.Date_Field__r.QualifiedApiName,localDateTime.date());
                    if(tzConfig.Time_Field__r.QualifiedApiName!=null)record.put(tzConfig.Time_Field__r.QualifiedApiName,localDateTime.time());
                }
                catch(Exception ex){
                    System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            		UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            		UTIL_Logging.logException(exLog);            
                }  
            }
        }
        catch(Exception ex) {
            System.debug('Error: ' + ex.getMessage() + '\n\n' + ex.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(ex, ACFS_Constants.CLASSNAME_CONTAINER_ERROR, ACFS_Constants.METHODNAME_CONTAINER_ERROR , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog);            
        }    
        return record;
    }           
}