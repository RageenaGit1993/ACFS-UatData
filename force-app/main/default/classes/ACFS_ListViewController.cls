public with sharing class ACFS_ListViewController {

    /**This is the list which will be passed to Visualforce Page and in turn passed to Flow from Visualforce**/
    public List <Case> selectedCases {get;set;}
    
    public ACFS_ListViewController(ApexPages.StandardSetController listcontroller) {
      
        selectedCases =  (List<case>) listcontroller.getSelected();
        
        /**Querying on the Selected records and fetching fields which are required in Flow **/
        selectedCases = [SELECT Id,Subject,Case_Revised_Required_Date_Time__c,Container__c 
                         FROM Case 
                         WHERE Id IN: selectedCases];
    }
    
}