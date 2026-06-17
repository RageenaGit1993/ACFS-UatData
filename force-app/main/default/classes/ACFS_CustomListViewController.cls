public with sharing class ACFS_CustomListViewController {
    /*apex method to fetch wrapper of list view*/ 
    @AuraEnabled
    public static list<listViewWrapper> listValues(string objectInfo,String whereClause){
 
        list<listViewWrapper> oListViewWrapper = new list<listViewWrapper>();
        
        String query = 'SELECT id, Name, DeveloperName FROM ListView WHERE sObjectType = : objectInfo ';
        if(String.isNotBlank(whereClause)){
            query += ' and '+ whereClause + ' ';
        }
        query += ' ORDER By Name ASC';
        
        System.debug(query);
        List<ListView> listViews = Database.query(query);
 
        for(ListView lv : listViews){ 
            listViewWrapper oWrapper = new listViewWrapper();
            oWrapper.label = lv.Name;
            oWrapper.developerName = lv.DeveloperName;
            oListViewWrapper.add(oWrapper);
        }
        
        return oListViewWrapper; 
    }
 
    /*wrapper class to store listView details*/ 
    public class listViewWrapper{
        @AuraEnabled public string label{get;set;} 
        @AuraEnabled public string developerName{get;set;} 
    }
}