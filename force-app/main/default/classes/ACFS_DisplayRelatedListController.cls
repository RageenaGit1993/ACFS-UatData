public with sharing class ACFS_DisplayRelatedListController {
    /*
Method Name : getAccRecords
Purpose : To get the wrapper of Columns and Headers
*/
    public static List<String> editableColumns = new List<String>{'Required_Date__c','Required_Time_From__c','Required_Time_To__c'};
        @AuraEnabled
        public static DataTableResponse getRecords(String recId,
                                                   String parentFldNam,
                                                   String strObjectName, 
                                                   String strFieldSetName,
                                                   String pageSize, 
                                                   String pageNumber,
                                                   String whereClause){  
                                                       
                                     System.debug('@ ACFS_DisplayRelatedListController whereClause' +whereClause );        
                                                       
                                                       //Get the fields from FieldSet
                                                       Schema.SObjectType SObjectTypeObj = Schema.getGlobalDescribe().get(strObjectName);
                                                       Schema.DescribeSObjectResult DescribeSObjectResultObj = SObjectTypeObj.getDescribe();            
                                                       Schema.FieldSet fieldSetObj = DescribeSObjectResultObj.FieldSets.getMap().get(strFieldSetName);
                                                       
                                                       //To hold the table hearders
                                                       List<DataTableColumns> lstDataColumns = new List<DataTableColumns>();
                                                       
                                                       //Field to be queried - fetched from fieldset
                                                       List<String> lstFieldsToQuery = new List<String>();
                                                       
                                                       //The final wrapper response to return to component
                                                       DataTableResponse response = new DataTableResponse();
                                                       
                                                       
                                                       for( Schema.FieldSetMember eachFieldSetMember : fieldSetObj.getFields() ){
                                                           String dataType = String.valueOf(eachFieldSetMember.getType()).toLowerCase();
                                                           System.debug('@ field name'+ JSON.serialize(eachFieldSetMember));
                                                           //This way we can set the type of a column
                                                           //We do not get the exact type from schema object which matches to lightning:datatable component structure
                                                           if(dataType == 'datetime'){
                                                               dataType = 'date';
                                                           }
                                                           if(dataType == 'date'){
                                                               dataType = 'date-local';
                                                           }
                                                           
                                                           String fieldApiName = String.valueOf(eachFieldSetMember.getFieldPath());
                                                           boolean isEditable = false;// editableColumns.contains(fieldApiName);
                                                           boolean isSortable = true;
                                                           //Create a wrapper instance and store label, fieldname and type.
                                                           DataTableColumns datacolumns = new DataTableColumns( String.valueOf(eachFieldSetMember.getLabel()) ,
                                                                                                               String.valueOf(eachFieldSetMember.getFieldPath()),
                                                                                                               String.valueOf(eachFieldSetMember.getType()).toLowerCase(),
                                                                                                               String.valueOf(isEditable),
                                                                                                               String.valueOf(isSortable));
                                                           lstDataColumns.add(datacolumns);
                                                           System.debug('columns'+JSON.serialize(lstDataColumns));
                                                           lstFieldsToQuery.add(String.valueOf(eachFieldSetMember.getFieldPath()));
                                                       }
                                                       
                                                       //Form an SOQL to fetch the data - Set the wrapper instance and return as response
                                                       if(! lstDataColumns.isEmpty()){            
                                                           response.lstDataTableColumns = lstDataColumns;
                                                           String query = 'SELECT Id, ' + String.join(lstFieldsToQuery, ',') + ' FROM ' + strObjectName;
                                                           if(pageSize==null){
                                                               pageSize='10';
                                                           }
                                                           if(pageNumber==null){
                                                               pageNumber='1';
                                                           }
                                                           
                                                           boolean appendWhereClause = true;
                                                           
                                                           if(String.isNotBlank(parentFldNam) && String.isNotBlank(recid)){
                                                               query +=' WHERE ' + parentFldNam + ' = \'' + recid + '\'';
                                                               appendWhereClause = false;
                                                           }
                                                           if ( String.isNotBlank( whereClause ) )  {
                                                               String appendClause = appendWhereClause ? ' WHERE ': ' and ';
                                                               query += appendClause + whereClause;  
                                                           }
                                                           Integer ps = Integer.valueOf(pageSize);
                                                           Integer pn = Integer.valueOf(pageNumber)-1;
                                                           query += ' limit '+ps+' OFFSET '+(ps*pn);
                                                           
                                                           System.debug(query);
                                                           response.lstDataTableData = Database.query(query);
                                                       }
                                                       System.debug('result'+ JSON.serialize(response.lstDataTableData));
                                                       return response;
                                                   }
    
    
    
    //Wrapper class to hold Columns with headers
    public class DataTableColumns {
        @AuraEnabled
        public String label {get;set;}
        @AuraEnabled      
        public String fieldName {get;set;}
        @AuraEnabled
        public String type {get;set;}
        // @AuraEnabled
        // public String editable {get;set;}
        @AuraEnabled
        public String sortable {get;set;}       
        
        
        //Create and set three variables label, fieldname and type as required by the lightning:datatable
        public DataTableColumns(String label, String fieldName, String type,String editable,String sortable){
            this.label = label;
            this.fieldName = fieldName;
            this.type = type; 
            //this.editable = editable;
            this.sortable = sortable;
        }
    }
    
    //Wrapper calss to hold response - This response is used in the lightning:datatable component
    public class DataTableResponse {
        @AuraEnabled
        public List<DataTableColumns> lstDataTableColumns {get;set;}
        @AuraEnabled
        public List<sObject> lstDataTableData {get;set;}                
        
        public DataTableResponse(){
            lstDataTableColumns = new List<DataTableColumns>();
            lstDataTableData = new List<sObject>();
        }
    }
    
    @AuraEnabled
    public static Integer getTotalCount(String recId, String parentFldNam,String strObjectName,String whereClause){
        String soqlStr = 'Select COUNT() From '+ strObjectName;
        boolean appendWhereClause = true;
        
        if(String.isNotBlank(parentFldNam) && String.isNotBlank(recid)){
            soqlStr +=' WHERE ' + parentFldNam + ' = \'' + recid + '\'';
            appendWhereClause = false;
        }
        if ( String.isNotBlank( whereClause ) )  {
            String appendClause = appendWhereClause ? ' WHERE ': ' and ';
            soqlStr += appendClause + whereClause;  
        }
        System.debug('@count query'+ soqlStr);
        Integer recCount= database.countQuery(soqlStr);
        return recCount;
    }
    
    @AuraEnabled
    public static boolean sendRecordsForPlanning(List<ACFS_Container__c> containerList,
                                                 String planningStatus,String wharfRequiredDate,String planningReference){
                                                     
                                                     system.debug('service_order_list::'+containerList);
                                                     system.debug('planningStatus::'+planningStatus);
                                                     system.debug('wharfRequiredDate::'+wharfRequiredDate);
                                                     system.debug('planningReference::'+planningReference);
                                                     
                                                     List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
                                                     
                                                     for(ACFS_Container__c container : containerList){
                                                         ACFS_Container__c containerToUpdate = new ACFS_Container__c();
                                                         containerToUpdate.id = container.Id;
                                                         containerToUpdate.VBS_Status__c = planningStatus;
                                                         containerToUpdate.Wharf_Req_Date__c = Date.valueOf(wharfRequiredDate);
                                                         containerToUpdate.VBS_Ref__c= planningReference;
                                                         containerListTOUpdate.add(containerToUpdate);            
                                                     }
                                                     
                                                     try{
                                                         if(!containerListTOUpdate.isEmpty()){
                                                             System.debug('@containers to Update'+JSON.serialize(containerListTOUpdate));
                                                             Database.update(containerListTOUpdate, false);
                                                         }
                                                     }Catch(Exception excp){
                                                         System.debug('@Excp'+excp);
                                                     }
                                                     return true;
                                                     
                                                 }
    
    
    @AuraEnabled
    public static boolean saveContainerRecords(List<ACFS_Container__c> containerList){
        system.debug('service_order_list:saveContainerRecords:'+containerList);
        
        try{
            if(!containerList.isEmpty()){
                Database.update(containerList, false);
            }
        }Catch(Exception excp){
            
        }
        return true;
        
    }
    
    
    @AuraEnabled
    public static boolean requestCancellation(List<ACFS_Container__c> containerList){
        system.debug('service_order_list:requestCancellation:'+containerList);
        List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Container__c container : containerList){
            ACFS_Container__c containerToUpdate = new ACFS_Container__c();
            containerToUpdate.id = container.Id;
            containerToUpdate.VBS_Status__c = 'Not Booked';
            containerToUpdate.Wharf_Req_Date__c = null;
            containerToUpdate.VBS_Ref__c = '';
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                List<Database.SaveResult> results = Database.update(containerListTOUpdate, false);
                System.debug('@results is '+ JSON.serialize(results));
            }
        }Catch(Exception excp){
            System.debug('@Exp is '+ excp);
        }
        return true;
        
    }
    
}