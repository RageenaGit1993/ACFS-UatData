/**
 * @description       : Controller class for lwc acfs_exception_screen
 * @author            : TQDev
 * @TestClass         : ACFS_ContainerExceptionControllerTest
 * @group             : 
 * @last modified on  : 12-11-2020
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   12-04-2020   TQDev                             Initial Version
**/

public with sharing class ACFS_ContainerExceptionController {
    
    /**
    * @description : Method to query container record fields to retrieve from custom metadata configuration
    * @author :TQDev | 12-04-2020 
    * @param : container record id
    **/
    @AuraEnabled(cacheable=true)
    public static ACFS_Container__c getContainerRecord(Id containerId){
        List<ACFS_Exception_Message__mdt> listExpMetaRecords = getExceptionMetadata();
        string queryFields = getFieldAPIToQuery(listExpMetaRecords);
        if(String.isNotBlank(queryFields)){
           string query ='';
            query += ' SELECT '+ queryFields ;
            query += ' FROM ACFS_Container__c ';
            query += ' WHERE Id=:containerId LIMIT 1';
            
            system.debug('-----> Query'+query);
            ACFS_Container__c containerRec = database.query(query);
            System.debug('-----> Container Rec:' + containerRec);
            return containerRec;  
        }else{
            return null;
        }               
    }
    
    /**
    * @description : Get all metadata configuration of Exception Message CMT
    * @author :TQDev | 12-4-2020 
    * @param : 
    **/
    @AuraEnabled(cacheable=true)
    public static List<ACFS_Exception_Message__mdt> getExceptionMetadata(){
        List<ACFS_Exception_Message__mdt> listExcepionMdtRecs = [SELECT Id, Priority__c, Grouping__c, Exception_Message_Field_API__c,Exception_Message__c,
                                                                 Due_Date_Field_API__c,Minimum_Offset__c , Maximum_Offset__c,Timeline__c, Action__c
                                                                 FROM ACFS_Exception_Message__mdt];
        
        return  listExcepionMdtRecs;     
          
    }
    
    /**
    * @description : get collection of fields to query from container record based on custom metadata configuration
    * @author :TQDev | 12-4-2020 
    * @param : list of custom metadata records 
    **/
    public static String getFieldAPIToQuery(List<ACFS_Exception_Message__mdt> listMDTRecords){
        Set<String> setQueryFields = new Set<String>();
        if(listMDTRecords.size()>0){            
            for(ACFS_Exception_Message__mdt expRec : listMDTRecords){
                if(String.isNotBlank(expRec.Exception_Message_Field_API__c)){
                   setQueryFields.add(expRec.Exception_Message_Field_API__c);
                }
                if(String.isNotBlank(expRec.Due_Date_Field_API__c)){
                   setQueryFields.add(expRec.Due_Date_Field_API__c);
                }
            }
        }
        System.debug('-----> Set:' + setQueryFields);
        List<String> listQueryFields = new List<String>(setQueryFields);
        return string.join(listQueryFields,',');
    }        
}