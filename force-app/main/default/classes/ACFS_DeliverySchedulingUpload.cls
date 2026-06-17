public with sharing class ACFS_DeliverySchedulingUpload {
    
    @invocableMethod(label='Delivery Scheduling Upload Collection')
    public static List<Response> execute (List<Request> requests) {

        List<Response> responseList = new List<Response>();

        for (Request curRequest : requests) {
            
            Response response = new Response();
            String htmlBody = '';
			//open table..
    		htmlBody = '<table border="1" style="border-collapse: collapse"><tr><th>Input String</th><th>Result</th></tr>';

            
            System.debug('@String'+ JSON.serialize(curRequest.csvString));
            List<String> deliveryDataList = curRequest.csvString?.split('\n');
            System.debug('@ containers'+JSON.serialize(deliveryDataList));
            
            // Split the individual port slot ref record
            // create map of container name and other attributes
            Map<String,Container> containerMap = new Map<String,Container>();

            for(String deliveryData: deliveryDataList){
                
                try{
                    System.debug('@ delivery Data'+ deliveryData);
                    
                    List<String>  containerDetails = deliveryData?.split('\\|');
                    System.debug('@ delivery Data split'+ JSON.serialize(containerDetails));
                    Container container = containerMap.get(containerDetails[1]);
                    if(container==null) container = new Container();
                    System.debug('@containerDetails[1]'+ containerDetails[0]);
                    System.debug('@container'+ container);
                    container.name = containerDetails[0];
                    container.deliveryDate = containerDetails[1];                   
                    container.timeFrom = containerDetails[2];                       
                    container.timeTo = containerDetails[3];                    
                    container.dockNo = containerDetails[4];
                    container.deliveryInstruction = containerDetails[5];
                    container.inputString = deliveryData;
                    containerMap.put(container.Name,container);
                    validateContainer(container);
                    
                    
                    
                }Catch(Exception exp){
                    System.debug('Exp'+exp);
                    htmlBody += '<tr><td>' + deliveryDataList + '</td><td>' + Label.VBS_INPUT_NOT_CORRECT + '</td></tr>';
                }
            }
            
            htmlBody = checkForDuplicateContainers(containerMap,getContainerNames(containerMap,false),htmlBody);            
            List<String> containerNames = getContainerNames(containerMap,false);
            System.debug('@ containerMap'+containerMap);
            System.debug('@ containerNames'+containerNames);
            
            List<ACFS_Container__c> containerList = new List<ACFS_Container__c>();
            if(!containerNames.isEmpty()){
                containerList = [select id,Name,Planning_Delivery_Date__c,Planning_Delivery_Time_From__c,
                Dock_Number__c,Remarks_Delivery__c,Portref__c  
                                                         from ACFS_Container__c where 
                                                         Name=:containerNames 
                                                         and CC_Status__c NOT IN ('Closed','Cancelled')];
                }
                
                checkContainersExist(containerMap,containerList);
                List<Database.SaveResult> saveResults= updateContainers(containerMap,containerList); 
                processResult(containerMap,saveResults,containerList);
                response.whereClause = processSuccess(containerMap);
               	response.html = processErrors(containerMap,htmlBody);
                 
           
            responseList.add(response);
        }
        return responseList;
    }

    private static List<Database.SaveResult> updateContainers(Map<String,Container> containerMap,List<ACFS_Container__c> containerList){
        List<ACFS_Container__c> containerListToUpdate = new List<ACFS_Container__c>();
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
        
        if(containerList!=null && !containerList.isEmpty()){
            for(ACFS_Container__c containerDB : containerList){
                
                String containerName = containerDB.Name;    
                //containerDBNameList.add(containerName);
                Container container = containerMap.get(containerName);               
                if(container==null) container = new Container();
                containerDB.Planning_Delivery_Date__c = setStringToDateFormat(container.deliveryDate);
                containerDB.Planning_Delivery_Time_From__c = container.timeFrom;
                containerDB.Planning_Delivery_Time_To__c = container.timeTo;
                containerDB.DS_Input_String__c = container.inputString;
                containerDB.Dock_Number__c = container.dockNo;
                containerDB.Remarks_Delivery__c = container.deliveryInstruction;
                containerDB.DS_Input_Last_Processed_Date_Time__c = System.now();
                containerListToUpdate.add(containerDB); 
            }
            
            
            
            if(!containerListToUpdate.isEmpty()){
                saveResults = Database.update(containerListToUpdate, false);
            }  
            
        }
       return  saveResults;
    } 

    private static String processErrors(Map<String,Container> containerMap,String html){
		String tempHtml = '';
        
        for(String containerName : containerMap.keySet()){
            Container container = containerMap.get(containerName);
            if(container!=null && container.hasError){
                tempHtml += '<tr><td>' + container.inputString + '</td><td>' + container.error + '</td></tr>';
            }
        }
        if(String.isBlank(tempHtml)){
            tempHtml += '<tr><td>' + 'No Error' + '</td><td>' + 'No Error' + '</td></tr>';
        }
        tempHtml += '</table>';
        
        return html+=tempHtml;
    }
    
    private static String processSuccess(Map<String,Container> containerMap){
        List<String> containerIds = new List<String>();
        
        for(String containerName : containerMap.keySet()){
            Container container = containerMap.get(containerName);
            if(container!=null && !container.hasError && container.containerId!=null){
                containerIds.add('\'' + container.containerId +'\'');
            }
        }
        if(containerIds.isEmpty())containerIds.add('\'\'');
        
        return 'Id In ('+ String.join(containerIds,',') + ')';
    }
    
    private static void processResult(Map<String,Container> containerMap,List<Database.SaveResult> saveResults,List<ACFS_Container__c> containerList){
        if(containerList!=null && !containerList.isEmpty()){
            Map<Id,ACFS_Container__c> mapOfContainerIdTOContainer = new Map<Id,ACFS_Container__c>(containerList);
                
                for (Database.SaveResult sr : saveResults) {
                    if (!sr.isSuccess()) {
                        System.debug('Failed --> '+sr);
                        // Operation Failed
                        ACFS_Container__c containerDB = mapOfContainerIdTOContainer.get(sr.getId());
                        if(containerDB!=null){
                            Container container = containerMap.get(containerDB.Name);
                            if(container!=null){
                                container.error += '\n'+sr.getErrors()[0].getMessage();
                                container.hasError = true;                                   
                            }
                            
                            
                        }
                        
                    }
                    
                    // If Is Success
                    if (sr.isSuccess()) {
                        ACFS_Container__c containerDB = mapOfContainerIdTOContainer.get(sr.getId());
                        if(containerDB!=null){
                            Container container = containerMap.get(containerDB.Name);
                            if(container!=null){
                                container.containerId = sr.getId();
                            }
                        }                        
                    }
                    
                }            
        }
    }

    private static String checkForDuplicateContainers(Map<String,Container> containerMap,List<String> containerNames ,String html){
        //Retrieve duplicate containers
        AggregateResult[] duplicateContainers = [SELECT Name, count(Id) FROM ACFS_Container__c 
                                                where Name=:containerMap.keyset() 
                                                    and CC_Status__c NOT IN ('Closed','Cancelled')
                                                    GROUP BY Name 
                                                    HAVING COUNT(Id) > 1];



        //Loop through our duplicate account names and add them to our set
        for (AggregateResult duplicateContainer : duplicateContainers)  {
            Container container = containerMap.get(duplicateContainer.get('Name').toString()); 
            if(container!=null){
                containerMap.remove(container.Name);
                html += '<tr><td>' + container.inputString + '</td><td>' + Label.VBS_DUPLICATE_CONTAINER + '</td></tr>';
            }
        }

        return html;
    }

    private static List<String> getContainerNames(Map<String,Container> containerMap,boolean hasError){
        List<String> containerNames = new List<String>();
        for(String containerName : containerMap.keySet()){
            if(hasError == containerMap.get(containerName).hasError){
                containerNames.add(containerName);
            }
        }
        return containerNames;
    }

    private static void validateContainer(Container container){
        
        if(container!=null){
            
            container.error += !checkDateValid(container.deliveryDate)?'<br>'+LABEL.VBS_FROM_DATE_NOT_VALID:'';
            container.error += !timeValid(container.timeFrom)?'<br>'+LABEL.VBS_CC_TO_TIME_NOT_VALID:'';
            container.error += !timeValid(container.timeTo)?'<br>'+LABEL.VBS_CC_TO_TIME_NOT_VALID:'';
            container.hasError = String.isNotBlank(container.error);
        } 
    }

    private static boolean checkDateValid(String dateStr){
        boolean dateValid = true;
        try{
            Date dt = Date.parse( dateStr );  
        }Catch(Exception exp){
            dateValid = false;
        }
        return dateValid;
    }
    
    private static boolean timeValid(String timeStr){
        boolean timeValid = true;
        
        try{
            List<String>  timeList = timeStr?.split(':');
            System.debug('timeList'+timeList);
            Integer hh = Integer.valueOf(timeList[0]);
            if(hh<0 || hh >24)
                timeValid= false;
            Integer mm =Integer.valueOf(timeList[1]);
            if(mm<0 || mm >60)
                  timeValid= false;
        }Catch(Exception exp){
            timeValid = false;
        }
        return timeValid;
    }    

    private static void checkContainersExist(Map<String,Container> containerMap,List<ACFS_Container__c> containerList){
        List<String> containerDBNameList = new List<String>();
       
       if(containerList!=null && !containerList.isEmpty()){
           for(ACFS_Container__c containerDB : containerList){
               containerDBNameList.add(containerDB.Name);
           }
       }
       
       for(String containerName : containerMap.keySet()){
           boolean containernameValid = containerDBNameList.contains(containerName);
           Container container = containerMap.get(containerName);
              if(container!=null && !container.hasError && !containernameValid){
                  container.error += '<br>'+Label.VBS_CONTAINER_MISSING;
                  container.hasError = true;                    
              }             
           
       } 
    }

    private static Date setStringToDateFormat(String myDate) {
            
        String[] strDate = myDate.split('\\/');
        Integer myIntDate = integer.valueOf(strDate[0]);
        Integer myIntMonth = integer.valueOf(strDate[1]);
        Integer myIntYear = integer.valueOf(strDate[2]);
        Date d = Date.newInstance(myIntYear, myIntMonth, myIntDate);
        return d;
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

    public class Container {
        public String name;
        public String deliveryDate;
        public String timeFrom;
        public String timeTo;
        public String dockNo;
        public String deliveryInstruction;
        
        public String error='';
        public boolean hasError = false;
        public String inputString;
        public Id containerId = null;        
    }
}