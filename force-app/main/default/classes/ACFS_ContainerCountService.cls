public with sharing class ACFS_ContainerCountService {
    
    public static void updateLocationContainerDetails(List<ACFS_Location__c> locationList){
        try{
            Map<id,ACFS_Location__c> locationMapToUpdate = new Map<id,ACFS_Location__c>(); 

            //Reset Count to Zero
            for(ACFS_Location__c location : locationList){

                ACFS_Location__c yard = new ACFS_Location__c();
                yard.Id = location.Id;
                yard.Total_Import_20FT__c = 0; 
                yard.Total_Export_20FT__c = 0; 
                yard.Total_Local_20FT__c = 0;  
                yard.Total_Import_40FT__c = 0;
                yard.Total_Export_40FT__c = 0;
                yard.Total_Local_40FT__c = 0;  

                locationMapToUpdate.put(yard.Id, yard);
            }
    
            List<String> listOf20Fts = Label.VBS_TYPE_SIZE_20_LIST.split(',');
            //Get list of 20Ft containers
            AggregateResult[] twentyFTResults = [SELECT ACFS_Current_Yard__c, Job_Type__c, COUNT(Id) total
                                                 FROM ACFS_Container__c WHERE ACFS_Current_Yard__c IN:locationList
                                                 and Type_Size__c=:listOf20Fts 
                                                 and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                                 GROUP BY ACFS_Current_Yard__c, Job_Type__c];
    
            for (AggregateResult ar : twentyFTResults) {
               
                Id currentYard = (Id) ar.get('ACFS_Current_Yard__c');
                //Id primaryYard = (Id) ar.get('Yard__c');
                String jobType = (String) ar.get('Job_Type__c');
                Decimal total = (Decimal) ar.get('total');

                //Id locId = currentYard != null ? currentYard : primaryYard;
                
                ACFS_Location__c yard = locationMapToUpdate.get(currentYard);
    
                if(yard == null){
                    yard = new ACFS_Location__c();
                    yard.Id = currentYard;
                } 
    
                if(String.isNotBlank(jobType) && jobType == 'Import'){
                    yard.Total_Import_20FT__c = total;              
                } 
                if(String.isNotBlank(jobType) && jobType == 'Export'){
                    yard.Total_Export_20FT__c = total;               
                }                  
                if(String.isNotBlank(jobType) && jobType == 'LCL'){
                    yard.Total_Local_20FT__c = total;              
                } 

                System.debug('ACFS_Location__c yard 20 Ft --> '+ yard);
    
                locationMapToUpdate.put(currentYard,yard);
    
            }
    
            List<String> listOf40Fts = Label.VBS_TYPE_SIZE_40_LIST.split(','); 
            //Get list of 40Ft containers
            AggregateResult[] fortyFTResults = [SELECT ACFS_Current_Yard__c, Job_Type__c, COUNT(Id) total
                                                 FROM ACFS_Container__c WHERE ACFS_Current_Yard__c IN:locationList
                                                 and Type_Size__c=:listOf40Fts 
                                                 and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') 
                                                 GROUP BY ACFS_Current_Yard__c, Job_Type__c];
    
            for (AggregateResult ar : fortyFTResults) {
               
                Id currentYard = (Id) ar.get('ACFS_Current_Yard__c');
                //Id primaryYard = (Id) ar.get('Yard__c');
                String jobType = (String) ar.get('Job_Type__c');
                Decimal total = (Decimal) ar.get('total');
                
                //Id locId = currentYard != null ? currentYard : primaryYard;

                ACFS_Location__c yard = locationMapToUpdate.get(currentYard);
    
                if(yard == null){
                    yard = new ACFS_Location__c();
                    yard.Id = currentYard;
                }    
    
                if(String.isNotBlank(jobType) && jobType == 'Import'){
                    yard.Total_Import_40FT__c = total;              
                } 
                if(String.isNotBlank(jobType) && jobType == 'Export'){
                    yard.Total_Export_40FT__c = total;               
                } 
                if(String.isNotBlank(jobType) && jobType == 'LCL'){
                    yard.Total_Local_40FT__c = total;               
                } 
    
                System.debug('ACFS_Location__c yard 40 FT --> '+ yard);
                locationMapToUpdate.put(currentYard,yard);
    
            }

            List<ACFS_Location__c> locationListToUpdate = locationMapToUpdate.values();
            //Create new List to Update                                                          
            List<ACFS_Location__c> locationNewListToUpdate = new List<ACFS_Location__c>();
    
            if(!locationListToUpdate.isEmpty()){
               //Get Map of existing Vessel Schedules
                Map<Id,ACFS_Location__c> existingLocMap = new Map<Id,ACFS_Location__c>([SELECT Id,
                                                                       Total_Import_20FT__c, Total_Import_40FT__c,
                                                                       Total_Export_20FT__c, Total_Export_40FT__c,
                                                                       Total_Local_20FT__c, Total_Local_40FT__c from ACFS_Location__c
                                                                       WHERE Id IN : locationMapToUpdate.keyset()]);
    
             //Loop to existing Map and compare it with new map and update if necessary    
             for(Id locationId: locationMapToUpdate.keyset()){
    
                ACFS_Location__c oldloc = existingLocMap.get(locationId);
                ACFS_Location__c newloc = locationMapToUpdate.get(locationId);
    
                if( oldloc != null && newloc != null ){    
                    
                    boolean totalImport20FtDifferent = (oldloc.Total_Import_20FT__c != null && newloc.Total_Import_20FT__c != null )?
                                                       (oldloc.Total_Import_20FT__c != newloc.Total_Import_20FT__c ?true:false): true;
                    boolean totalImport40FtDifferent = (oldloc.Total_Import_40FT__c != null && newloc.Total_Import_40FT__c != null )?
                                                       (oldloc.Total_Import_40FT__c != newloc.Total_Import_40FT__c ?true:false): true;
                    boolean totalExport20FtDifferent = (oldloc.Total_Export_20FT__c != null && newloc.Total_Export_20FT__c != null )?
                                                       (oldloc.Total_Export_20FT__c != newloc.Total_Export_20FT__c ?true:false): true;
                    boolean totalExport40FtDifferent = (oldloc.Total_Export_40FT__c != null && newloc.Total_Export_40FT__c != null )?
                                                       (oldloc.Total_Export_40FT__c != newloc.Total_Export_40FT__c ?true:false): true;
                    boolean totalLCL20FtDifferent    = (oldloc.Total_Local_20FT__c != null && newloc.Total_Local_20FT__c != null )?
                                                       (oldloc.Total_Local_20FT__c != newloc.Total_Local_20FT__c ?true:false): true;
                    boolean totalLCL40FtDifferent    = (oldloc.Total_Local_40FT__c != null && newloc.Total_Local_40FT__c != null )?
                                                       (oldloc.Total_Local_40FT__c != newloc.Total_Local_40FT__c ?true:false): true;
                    
                    boolean updateNeeded =  (totalImport20FtDifferent || totalImport40FtDifferent || 
                                            totalExport20FtDifferent || totalExport40FtDifferent ||
                                            totalLCL20FtDifferent || totalLCL40FtDifferent);
    
                   if( updateNeeded ){
                        locationNewListToUpdate.add(newloc);
                    }
                }
             }
    
             //Update new list containing change in values
             if(!locationListToUpdate.isEmpty()){
                Database.update(locationNewListToUpdate,false);
             }
               
            }                 
        }Catch(Exception exp){
            System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_YardContainerTotalBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog); 
        }    
    }

    public static void updateCustomerContainerDetails(List<Account> customerList){
        try{
            Map<id,Account> customerMapToUpdate = new Map<id,Account>(); 

            for(Account customer : customerList){

                Account account = new Account();
                account.Id = customer.Id;
                account.Total_Import_20FT__c = 0; 
                account.Total_Export_20FT__c = 0; 
                account.Total_Local_20FT__c = 0;  
                account.Total_Import_40FT__c = 0;
                account.Total_Export_40FT__c = 0;
                account.Total_Local_40FT__c = 0;  

                customerMapToUpdate.put(account.Id, account);
            }
    
            List<String> listOf20Fts = Label.VBS_TYPE_SIZE_20_LIST.split(',');
            //Get list of 20Ft containers
            AggregateResult[] twentyFTResults = [SELECT Billing_Party__c, Job_Type__c, COUNT(Id) total
                                                 FROM ACFS_Container__c WHERE Billing_Party__c IN:customerList and Type_Size__c=:listOf20Fts 
                                                 and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') and ACFS_Current_Yard__c != null 
                                                 GROUP BY Billing_Party__c, Job_Type__c];

            System.debug('AggregateResult twentyFTResults --> '+twentyFTResults);
    
            for (AggregateResult ar : twentyFTResults) {
               
                Id customerId = (Id) ar.get('Billing_Party__c');
                String jobType = (String) ar.get('Job_Type__c');
                Decimal total = (Decimal) ar.get('total');
                
                Account account = customerMapToUpdate.get(customerId);
    
                if(account == null){
                    account = new Account();
                    account.Id = customerId;
                } 
    
                if(String.isNotBlank(jobType) && jobType == 'Import'){
                    account.Total_Import_20FT__c = total;              
                } 
                if(String.isNotBlank(jobType) && jobType == 'Export'){
                    account.Total_Export_20FT__c = total;               
                }                  
                if(String.isNotBlank(jobType) && jobType == 'LCL'){
                    account.Total_Local_20FT__c = total;              
                } 

                System.debug('Account yard 20 Ft --> '+ account);
    
                customerMapToUpdate.put(customerId,account);
    
            }
    
            List<String> listOf40Fts = Label.VBS_TYPE_SIZE_40_LIST.split(','); 
            //Get list of 40Ft containers
            AggregateResult[] fortyFTResults = [SELECT Billing_Party__c, Job_Type__c, COUNT(Id) total
                                                 FROM ACFS_Container__c WHERE Billing_Party__c IN:customerList and Type_Size__c=:listOf40Fts 
                                                 and CC_Status__c NOT IN ('Closed','Cancelled','CLOSED','CANCELLED') and ACFS_Current_Yard__c != null 
                                                 GROUP BY Billing_Party__c, Job_Type__c];

            System.debug('AggregateResult fortyFTResults --> '+fortyFTResults);
    
            for (AggregateResult ar : fortyFTResults) {
               
                Id customerId = (Id) ar.get('Billing_Party__c');
                String jobType = (String) ar.get('Job_Type__c');
                Decimal total = (Decimal) ar.get('total');
                
                Account account = customerMapToUpdate.get(customerId);
    
                if(account == null){
                    account = new Account();
                    account.Id = customerId;
                }    
    
                if(String.isNotBlank(jobType) && jobType == 'Import'){
                    account.Total_Import_40FT__c = total;              
                } 
                if(String.isNotBlank(jobType) && jobType == 'Export'){
                    account.Total_Export_40FT__c = total;               
                } 
                if(String.isNotBlank(jobType) && jobType == 'LCL'){
                    account.Total_Local_40FT__c = total;               
                } 
    
                System.debug('Account yard 40 FT --> '+ account);
                customerMapToUpdate.put(customerId,account);
    
            }

            List<Account> customerListToUpdate = customerMapToUpdate.values();
            //Create new List to Update                                                          
            List<Account> customerNEWListToUpdate = new List<Account>();
    
            if(!customerListToUpdate.isEmpty()){
               //Get Map of existing Vessel Schedules
                Map<Id,Account> existingLocMap = new Map<Id,Account>([SELECT Id,
                                                                       Total_Import_20FT__c, Total_Import_40FT__c,
                                                                       Total_Export_20FT__c, Total_Export_40FT__c,
                                                                       Total_Local_20FT__c, Total_Local_40FT__c from Account
                                                                       WHERE Id IN : customerMapToUpdate.keyset()]);
    
             //Loop to existing Map and compare it with new map and update if necessary    
             for(Id accId: customerMapToUpdate.keyset()){
    
                Account oldCustomerRec = existingLocMap.get(accId);
                Account newCustomerRec = customerMapToUpdate.get(accId);
    
                if( oldCustomerRec != null && newCustomerRec != null ){    
                    
                    boolean totalImport20FtDifferent = (oldCustomerRec.Total_Import_20FT__c != null && newCustomerRec.Total_Import_20FT__c != null )?
                                                       (oldCustomerRec.Total_Import_20FT__c != newCustomerRec.Total_Import_20FT__c ?true:false): true;
                    boolean totalImport40FtDifferent = (oldCustomerRec.Total_Import_40FT__c != null && newCustomerRec.Total_Import_40FT__c != null )?
                                                       (oldCustomerRec.Total_Import_40FT__c != newCustomerRec.Total_Import_40FT__c ?true:false): true;
                    boolean totalExport20FtDifferent = (oldCustomerRec.Total_Export_20FT__c != null && newCustomerRec.Total_Export_20FT__c != null )?
                                                       (oldCustomerRec.Total_Export_20FT__c != newCustomerRec.Total_Export_20FT__c ?true:false): true;
                    boolean totalExport40FtDifferent = (oldCustomerRec.Total_Export_40FT__c != null && newCustomerRec.Total_Export_40FT__c != null )?
                                                       (oldCustomerRec.Total_Export_40FT__c != newCustomerRec.Total_Export_40FT__c ?true:false): true;
                    boolean totalLCL20FtDifferent    = (oldCustomerRec.Total_Local_20FT__c != null && newCustomerRec.Total_Local_20FT__c != null )?
                                                       (oldCustomerRec.Total_Local_20FT__c != newCustomerRec.Total_Local_20FT__c ?true:false): true;
                    boolean totalLCL40FtDifferent    = (oldCustomerRec.Total_Local_40FT__c != null && newCustomerRec.Total_Local_40FT__c != null )?
                                                       (oldCustomerRec.Total_Local_40FT__c != newCustomerRec.Total_Local_40FT__c ?true:false): true;
                    
                    boolean updateNeeded =  (totalImport20FtDifferent || totalImport40FtDifferent || 
                                            totalExport20FtDifferent || totalExport40FtDifferent ||
                                            totalLCL20FtDifferent || totalLCL40FtDifferent);
    
                   // htmlBody += '<tr><td>' + oldVS.Id + '</td><td>' + oldVS.Name + '</td><td>' + updateNeeded + '</td></tr>';
                    //Add to new List only if any one of the matrics is different
                    if( updateNeeded ){
                        customerNEWListToUpdate.add(newCustomerRec);
                    }
                }
             }
    
             //Update new list containing change in values
             if(!customerListToUpdate.isEmpty()){
                Database.update(customerNEWListToUpdate,false);
             }
               
            }                 
        }Catch(Exception exp){
            System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
            UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_CustomerContainerTotalBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
            UTIL_Logging.logException(exLog); 
        }  
    }
}