public with sharing class ACFS_ContainerMissingInformationHandler {
    
    public ACFS_ContainerMissingInformationHandler() {
        
    }
    @InvocableMethod
    public static void runCaseAssignmentRules(List<Id> listOfCaseIds){
         //Fetching the assignment rules on case
        AssignmentRule AR = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
        //Creating the DMLOptions for "Assign using active assignment rules" checkbox
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;

        list<Case> casesToUpdate = [Select Id FROM Case where Id =: listOfCaseIds];
        //casesToUpdate.setOptions(dmlopts);
        try{
            database.update(casesToUpdate,dmlOpts);
        }Catch(Exception ex){
            system.debug('An error occured while running assignment rules & the error message is '+ex.getMessage());
            System.debug('@ Cause '+ex.getCause()+'@ type '+ex.getTypeName());
        }
        
    }
   
}