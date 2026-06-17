public class ACFS_DetentionCostCalculationBatchJob implements Database.Batchable<sObject>, Database.Stateful {

    public String whereClause = '';

    public ACFS_DetentionCostCalculationBatchJob() {
           this.whereClause =Label.ACFS_DETENTION_CRITERIA;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {

        String soql = 'select Id, Detention_Cost__c, Total_Days_in_Detention__c, Previous_Days_in_Detention__c, Recalculate_Detention_Cost__c, Detention_Rate_Card__c, Detention_Rate_Card__r.Tier_1_Description__c, Detention_Rate_Card__r.Tier_1_Day_End__c,Detention_Rate_Card__r.Tier_1_Rate__c,Detention_Rate_Card__r.Tier_2_Description__c, Detention_Rate_Card__r.Tier_2_Day_End__c,Detention_Rate_Card__r.Tier_2_Rate__c,Detention_Rate_Card__r.Tier_3_Description__c, Detention_Rate_Card__r.Tier_3_Day_End__c,Detention_Rate_Card__r.Tier_3_Rate__c, Detention_Rate_Card__r.Tier_4_Description__c, Detention_Rate_Card__r.Tier_4_Day_End__c,Detention_Rate_Card__r.Tier_4_Rate__c, Detention_Rate_Card__r.Destination_Free_Days_Detention__c from ACFS_Container__c WHERE  Detention_Rate_Card__c != null and CC_Status__c NOT IN (\'Closed\',\'Cancelled\',\'CLOSED\',\'CANCELLED\') and Total_Days_in_Detention__c > 0';
             
        if(String.isNotBlank(this.whereClause)){
            soql += ' and ' + this.whereClause;
        }   

        System.debug('@ACFS_DetentionCostCalculationBatchJob soql'+JSON.serialize(soql));
        
        Database.QueryLocator q = Database.getQueryLocator(soql);
        return q;

    }

    public void execute(Database.BatchableContext bc, List<ACFS_Container__c> scope){

        List<ACFS_Container__c> containerToUpdate = new List<ACFS_Container__c>();
        System.debug('Container size --> '+scope.size());
        try{
            for(ACFS_Container__c container: scope){

                 if(container.Previous_Days_in_Detention__c != container.Total_Days_in_Detention__c || container.Recalculate_Detention_Cost__c){
                    containerToUpdate.add(container);
                }
            }

            Decimal totalDetentionDays;
            for(ACFS_Container__c con : containerToUpdate){

                System.debug('Container Id --> '+con.Id);
                totalDetentionDays = con.Total_Days_in_Detention__c + con.Detention_Rate_Card__r.Destination_Free_Days_Detention__c;
                System.debug('totalDetentionDays --> '+totalDetentionDays);
                Decimal tier_1_Count = !String.isBlank(con.Detention_Rate_Card__r.Tier_1_Description__c) && totalDetentionDays > con.Detention_Rate_Card__r.Destination_Free_Days_Detention__c 
                ? String.isBlank(con.Detention_Rate_Card__r.Tier_1_Description__c) ? 0 
                    : con.Detention_Rate_Card__r.Tier_1_Day_End__c == NULL  ? (totalDetentionDays-con.Detention_Rate_Card__r.Destination_Free_Days_Detention__c)*con.Detention_Rate_Card__r.Tier_1_Rate__c : totalDetentionDays < con.Detention_Rate_Card__r.Tier_1_Day_End__c ? (totalDetentionDays-con.Detention_Rate_Card__r.Destination_Free_Days_Detention__c)*con.Detention_Rate_Card__r.Tier_1_Rate__c
                    :(con.Detention_Rate_Card__r.Tier_1_Day_End__c-con.Detention_Rate_Card__r.Destination_Free_Days_Detention__c)*con.Detention_Rate_Card__r.Tier_1_Rate__c
                : 0;
                
                System.debug(' **** Tier 1 Count is --> **** '+tier_1_Count);

                Decimal tier_2_Count = !String.isBlank(con.Detention_Rate_Card__r.Tier_2_Description__c) && totalDetentionDays > con.Detention_Rate_Card__r.Tier_1_Day_End__c 
                ? String.isBlank(con.Detention_Rate_Card__r.Tier_2_Description__c) ? 0 
                : con.Detention_Rate_Card__r.Tier_2_Day_End__c == NULL  ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_1_Day_End__c)*con.Detention_Rate_Card__r.Tier_2_Rate__c : totalDetentionDays < con.Detention_Rate_Card__r.Tier_2_Day_End__c ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_1_Day_End__c)*con.Detention_Rate_Card__r.Tier_2_Rate__c
                :(con.Detention_Rate_Card__r.Tier_2_Day_End__c-con.Detention_Rate_Card__r.Tier_1_Day_End__c)*con.Detention_Rate_Card__r.Tier_2_Rate__c
                : 0;                

                System.debug(' **** Tier 2 Count is --> **** '+tier_2_Count);

                Decimal tier_3_Count = !String.isBlank(con.Detention_Rate_Card__r.Tier_3_Description__c) && totalDetentionDays > con.Detention_Rate_Card__r.Tier_2_Day_End__c 
                ? String.isBlank(con.Detention_Rate_Card__r.Tier_3_Description__c) ? 0 
                : con.Detention_Rate_Card__r.Tier_3_Day_End__c == NULL  ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_2_Day_End__c)*con.Detention_Rate_Card__r.Tier_3_Rate__c : totalDetentionDays < con.Detention_Rate_Card__r.Tier_3_Day_End__c ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_2_Day_End__c)*con.Detention_Rate_Card__r.Tier_3_Rate__c
                :(con.Detention_Rate_Card__r.Tier_3_Day_End__c-con.Detention_Rate_Card__r.Tier_2_Day_End__c)*con.Detention_Rate_Card__r.Tier_3_Rate__c
                : 0; 

                System.debug(' **** Tier 3 Count is --> **** '+tier_3_Count);

                Decimal tier_4_Count = !String.isBlank(con.Detention_Rate_Card__r.Tier_4_Description__c) && totalDetentionDays > con.Detention_Rate_Card__r.Tier_3_Day_End__c 
                ? String.isBlank(con.Detention_Rate_Card__r.Tier_4_Description__c) ? 0 
                : con.Detention_Rate_Card__r.Tier_4_Day_End__c == NULL  ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_3_Day_End__c)*con.Detention_Rate_Card__r.Tier_4_Rate__c : totalDetentionDays < con.Detention_Rate_Card__r.Tier_4_Day_End__c ? (totalDetentionDays-con.Detention_Rate_Card__r.Tier_3_Day_End__c)*con.Detention_Rate_Card__r.Tier_4_Rate__c
                :(con.Detention_Rate_Card__r.Tier_4_Day_End__c-con.Detention_Rate_Card__r.Tier_3_Day_End__c)*con.Detention_Rate_Card__r.Tier_4_Rate__c
                : 0; 

                System.debug(' **** Tier 4 Count is --> **** '+tier_4_Count);

                con.Detention_Cost__c = tier_1_Count + tier_2_Count + tier_3_Count + tier_4_Count;
                con.Previous_Days_in_Detention__c = con.Total_Days_in_Detention__c;
                con.Recalculate_Detention_Cost__c = false;

                System.debug(' **** con.Detention_Cost__c --> **** '+con.Detention_Cost__c);

            }

            Database.update(containerToUpdate, false);
            
           // Database.update(scope, false);            
            
        }Catch(Exception exp){
             System.debug('Error: ' + exp.getMessage() + '\n\n' + exp.getStackTraceString());
        	UTIL_Logging.ExceptionLog exLog = new UTIL_Logging.ExceptionLog(exp, 'ACFS_DetentionCostCalculationBatchJob','execute' , '', UTIL_Logging.DEBUG_LEVEL_ERROR);
        	UTIL_Logging.logException(exLog); 
        }
    }

    public void finish(Database.BatchableContext bc){
    }
}