public with sharing class ACFS_UpdateContainerToPlanningState {
    @invocableMethod(label='Get List of Containers')
    public static List<Response> execute (List<Request> requests) {

        List<Response> responseList = new List<Response>();
        for (Request curRequest : requests) {

            Response response = new Response();
            System.debug('@String'+ JSON.serialize(curRequest.csvString));
            List<String> containerNames = curRequest.csvString?.split('\n');
            System.debug('@ containers'+JSON.serialize(containerNames));
            List<ACFS_Container__c> containers = [select id,Name from ACFS_Container__c where Name=:containerNames];
            List<String> returnedcontainerNames = new List<String>();

            List<String> containerIds = new List<String>();
            for(ACFS_Container__c container:containers ){
                containerIds.add('\'' + container.id +'\'');
                returnedcontainerNames.add(container.Name);
            }

            if(containerIds.isEmpty())containerIds.add('\'\'');

            response.whereClause = 'Id In ('+ String.join(containerIds,',') + ')';
            response.updateStatus = true;
            response.html = processErrors(returnedcontainerNames,containerNames);
            responseList.add(response);
        }

        return responseList;
    }

    private static String processErrors(List<String> returnedcontainerNames,List<String> containerNames){
       
        //open table..
        String tempHtml = '<table border="1" style="border-collapse: collapse"><tr><th>Container Number</th><th>Status</th></tr>';

        
        for(String containerName : containerNames){
            
            if(!returnedcontainerNames.contains(containerName)){
                tempHtml += '<tr><td>' + containerName + '</td><td>' + 'Not Found' + '</td></tr>';
            }
        }
        if(String.isBlank(tempHtml)){
            tempHtml += '<tr><td>' + 'No Error' + '</td><td>' + 'No Error' + '</td></tr>';
        }
        tempHtml += '</table>';
        
        return tempHtml;
    }

    public class Request {
        @invocableVariable
        public String csvString;
    }

    public class Response {
        @invocableVariable
        public boolean updateStatus;
        @invocableVariable
        public String whereClause;
        @invocableVariable
        public String html;

    }
}