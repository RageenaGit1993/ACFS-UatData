public with sharing class ACFS_LightningDataTableController {
    /*
Method Name : getAccRecords
Purpose : To get the wrapper of Columns and Headers
*/

    /*public static List<String> editableColumns = new List<String>{'Required_Date__c','Required_Time_From__c','Required_Time_To__c','Delivery_Method__c',
        'Planning_Delivery_Date__c','Planning_Delivery_Time_From__c','Planning_Delivery_Time_To__c','Requested_unpack_pack_date__c','ACFS_Feedback__c',
        'Remarks_Delivery__c','Customer_Feedback__c','Remarks_Collection__c'};*/

    public static List<String> editableColumns = new List<String>();

    static{
        String[] columnsList1 = Label.Editable_Columns_List1.split(',');
        String[] columnsList2 = Label.Editable_Columns_List2.split(',');
        editableColumns.addAll(columnsList1);
        editableColumns.addAll(columnsList2);
    }

    public static List<String> editableColumnsForOrderRegistration = new List<String>{'Seal_No_Customer_Supplied__c','Type_Size_Customer_Supplied__c','Cargo_Type_Customer_Supplied__c','Temperature_Customer_Supplied__c','PRA_Lodged_Date__c',
    'Gross_Weight_Customer_Supplied__c','Tare_Weight_Customer_Supplied__c','IMO_Code_Customer_Supplied__c','UN_Code_Customer_Supplied__c','Door_Direction_Delivery_Cust_Supp__c','Planned_unpack_pack_date__c'};
    @AuraEnabled
    public static DataTableResponse getRecords(String strObjectName, 
                                               String strFieldSetName,
                                               String pageSize, 
                                               String pageNumber,
                                               String whereClause){                
                                                   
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

                                                   editableColumns.addAll(editableColumnsForOrderRegistration);

                                                   /*if(strFieldSetName.contains('_Order_Container_List')){
                                                       editableColumns.add('Name');
                                                   }*/

                                                   for( Schema.FieldSetMember eachFieldSetMember : fieldSetObj.getFields() ){
                                                       String dataType = String.valueOf(eachFieldSetMember.getType()).toLowerCase();
                                                       //This way we can set the type of a column
                                                       //We do not get the exact type from schema object which matches to lightning:datatable component structure

                                                       if(dataType == 'datetime'){
                                                           dataType = 'date';
                                                       }
                                                       if(dataType == 'date'){
                                                           dataType = 'date-local';
                                                       }
                                                       
                                                       String fieldLabel = String.valueOf(eachFieldSetMember.getLabel());
                                                       String fieldApiName = String.valueOf(eachFieldSetMember.getFieldPath());
                                                       String fieldType = dataType; //String.valueOf(eachFieldSetMember.getType()).toLowerCase();
                                                       boolean isEditable = editableColumns.contains(fieldApiName);

                                                       if(fieldApiName == 'Warehouse__c'){
                                                            fieldApiName = 'Warehouse__r.Name';
                                                            fieldType = 'string';
                                                       }

                                                       //Create a wrapper instance and store label, fieldname and type.
                                                       DataTableColumns datacolumns = new DataTableColumns( fieldLabel ,
                                                                                                            fieldApiName,
                                                                                                            fieldType,
                                                                                                           isEditable);
                                                       lstDataColumns.add(datacolumns);
                                                       System.debug('columns'+JSON.serialize(lstDataColumns));
                                                       lstFieldsToQuery.add(fieldApiName);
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
                                                       if(String.isNotBlank(whereClause)){
                                                           query += ' where '+ whereClause + ' ';
                                                       }
                                                       Integer ps = Integer.valueOf(pageSize);
                                                       Integer pn = Integer.valueOf(pageNumber)-1;
                                                       query += ' limit '+ps+' OFFSET '+(ps*pn);
                                                       
                                                       System.debug('@@ Query --> '+query);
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
        @AuraEnabled
        public Boolean editable {get;set;}       
        
        
        //Create and set three variables label, fieldname and type as required by the lightning:datatable
        public DataTableColumns(String label, String fieldName, String type, Boolean editable){
            this.label = label;
            this.fieldName = fieldName;
            this.type = type; 
            this.editable = editable;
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
    public static Integer getTotalCount(String strObjectName,String whereClause){
        String soqlStr = 'Select COUNT() From '+ strObjectName;
        if(String.isNotBlank(whereClause)){
            soqlStr += ' where '+ whereClause + ' ';
        }
        Integer recCount= database.countQuery(soqlStr);
        return recCount;
    }
    
    @AuraEnabled
    public static boolean sendRecordsForPlanning(List<ACFS_Container__c> containerList){
        system.debug('service_order_list::'+containerList);
        List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Container__c container : containerList){
            ACFS_Container__c containerToUpdate = new ACFS_Container__c();
            containerToUpdate.id = container.Id;
            containerToUpdate.Scheduling_Status__c = 'Planning';
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                Database.update(containerListTOUpdate, false);
            }
        }Catch(Exception excp){
            
        }
        return true;
        
    }
    
        @AuraEnabled
    public static boolean requestForDelivery(List<ACFS_Container__c> containerList){
        system.debug('service_order_list:requestForDelivery:'+containerList);
        List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Container__c container : containerList){
            ACFS_Container__c containerToUpdate = new ACFS_Container__c();
            containerToUpdate.id = container.Id;
            containerToUpdate.Required_Date__c = System.today();
            containerToUpdate.Required_Time_From__c = system.now().hour()+ ':00';
            containerToUpdate.Scheduling_Status__c = 'Requested';
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                Database.update(containerListTOUpdate, false);
            }
        }Catch(Exception excp){
            
        }
        return true;
        
    }
    
    @AuraEnabled
    public static boolean saveContainerRecords(List<ACFS_Container__c> containerList, String eventSrc){
        system.debug('service_order_list:saveContainerRecords:'+containerList);        
        String msg = ''; 

        try{
             for(ACFS_Container__c container : containerList){
                if('Collection' == eventSrc){                    
                    container.Collection_Status__c  = 'Requested';
                }
             }
            if(!containerList.isEmpty()){
                //Database.update(containerList, false);
                update containerList;
            }
        }catch(DmlException e){
            //Any type of Validation Rule error message, Required field missing error message, Trigger error message etc..
            //we can get from DmlException 

            //Get All DML Messages
            for (Integer i = 0; i < e.getNumDml(); i++) {
                //Get Validation Rule & Trigger Error Messages
                String errMsg = e.getDmlMessage(i);
                List<String> validTimes = new List<String>();

                if(errMsg.contains('Collection Date cannot be from the past')){
                    msg ='Invalid Date - Collection Date cannot be from the past.';
                }
                else if(errMsg.contains('Delivery Date cannot be from the past')){
                    msg ='Invalid Date - Delivery Date cannot be from the past.';
                }
                else if((errMsg.contains('From') || errMsg.contains('To')) && (errMsg.contains('restricted picklist field'))){                    

                    msg =+errMsg+'.<br>'+' Invalid Format error - From and To Time must be in hh:mm format (eg: 09:00)'+'.<br>' ;

                }else if(errMsg.contains('Collection Time') && (errMsg.contains('restricted picklist field'))){                    

                    msg =+errMsg+'.<br>'+' Invalid Format error - From and To Time must be in hh:mm format (eg: 09:00)'+'.<br>' ;

                }else{
                    msg =+ e.getDmlMessage(i) ;
                 }
                
            }
            //throw DML exception message
            throw new AuraHandledException(msg);
             
        }Catch(Exception excp){
            System.debug('service_order_list:saveContainerRecords:Exception'+excp);
        }
        return true;
        
    }
    
    @AuraEnabled
    public static boolean requestCollection(List<ACFS_Container__c> containerList){
        system.debug('service_order_list:requestCollection:'+containerList);
        List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Container__c container : containerList){
            ACFS_Container__c containerToUpdate = new ACFS_Container__c();
            containerToUpdate.id = container.Id;
            containerToUpdate.Collection_Status__c  = 'Requested';
            containerToUpdate.Collection_Date__c = System.today();
            DateTime dt = DateTime.now(); 
            String formatedDt = dt.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');            
            containerToUpdate.Collection_Time__c = (dt.hour()) + ':00';
            containerToUpdate.Collection_Date_Time_GMT_Text__c = formatedDt;
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                Database.update(containerListTOUpdate, false);
            }
        }Catch(Exception excp){
            
        }
        return true;
        
    }  

    @AuraEnabled
    public static boolean requestForUnpack(List<ACFS_Container__c> containerList){
        system.debug('service_order_list:requestForUnpack:'+containerList);
        List<ACFS_Container__c> containerListTOUpdate = new List<ACFS_Container__c>();
        
        for(ACFS_Container__c container : containerList){
            ACFS_Container__c containerToUpdate = new ACFS_Container__c();
            containerToUpdate.id = container.Id;
            containerToUpdate.Requested_unpack_pack_date__c = System.today();
            DateTime dt = DateTime.now(); 
            String formatedDt = dt.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'');            
            //containerToUpdate.Collection_Time__c = (dt.hour()) + ':00';
            //containerToUpdate.Collection_Date_Time_GMT_Text__c = formatedDt;
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                Database.update(containerListTOUpdate, false);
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
 			containerToUpdate.Scheduling_Status__c = 'Cancelled';
            containerListTOUpdate.add(containerToUpdate);            
        }
        
        try{
            if(!containerListTOUpdate.isEmpty()){
                Database.update(containerListTOUpdate, false);
            }
        }Catch(Exception excp){
            
        }
        return true;
        
    }
    
}