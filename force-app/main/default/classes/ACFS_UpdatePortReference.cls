public with sharing class ACFS_UpdatePortReference {
    @invocableMethod(label='Convert Comma-separated-values to String Collection')
    public static List<Response> execute (List<Request> requests) {
        
        List<Response> responseList = new List<Response>();
        for (Request curRequest : requests) {
            
            Response response = new Response();
            String htmlBody = '';
			//open table..
    		htmlBody = '<table border="1" style="border-collapse: collapse"><tr><th>Input String</th><th>Result</th></tr>';

            
            System.debug('@String'+ JSON.serialize(curRequest.csvString));
            List<String> portSlotRefList = curRequest.csvString?.split('\n');
            System.debug('@ containers'+JSON.serialize(portSlotRefList));
            
            // Split the individual port slot ref record
            // create map of container name and other attributes
            Map<String,Container> containerMap = new Map<String,Container>();
            
            for(String portSlotRef: portSlotRefList){
                
                try{
                    System.debug('@ port ref'+ portSlotRef);
                    
                    List<String>  containerDetails = portSlotRef?.split('\\|');
                    System.debug('@ port ref split'+ JSON.serialize(containerDetails));
                    Container container = containerMap.get(containerDetails[1]);
                    if(container==null) container = new Container();
                    System.debug('@containerDetails[1]'+ containerDetails[1]);
                    System.debug('@container'+ container);
                    container.terminal = containerDetails[0];
                    container.Name = containerDetails[1];                   
                    container.fromDate = containerDetails[2];                    
                    container.fromTime = containerDetails[3];
                    container.ccfromTime = containerDetails[4];
                    container.toDate = containerDetails[5];                
                    container.toTime = containerDetails[6];
                    container.cctoTime = containerDetails[7];
                    container.portref = containerDetails[8];
                    container.inputString = portSlotRef;
                    containerMap.put(container.Name,container);
                    validateContainer(container);
                    
                    
                    
                }Catch(Exception exp){
                    System.debug('Exp'+exp);
                    htmlBody += '<tr><td>' + portSlotRef + '</td><td>' + Label.VBS_INPUT_NOT_CORRECT + '</td></tr>';
                }
            }
            
            htmlBody = checkForDuplicateContainers(containerMap,getContainerNames(containerMap,false),htmlBody);            
            List<String> containerNames = getContainerNames(containerMap,false);
            System.debug('@ containerMap'+containerMap);
            System.debug('@ containerNames'+containerNames);
            
            List<ACFS_Container__c> containerList = new List<ACFS_Container__c>();
            if(!containerNames.isEmpty()){
                containerList = [select id,Name,Port_Time_Slot_FROM_Date__c,Port_Time_Slot_FROM_Time__c,
                                                         Port_Time_Slot_TO_Date__c,Port_Time_Slot_TO_Time__c,Portref__c,Vessel_Schedule__r.ACFS_Code__c  
                                                         from ACFS_Container__c where 
                                                         Name=:containerNames 
                                                         and CC_Status__c NOT IN ('Closed','Cancelled')];
                }
                
                checkTerminalMatch(containerMap,containerList);                              
                checkContainersExist(containerMap,containerList);
                List<Database.SaveResult> saveResults= updateContainers(containerMap,containerList); 
                processResult(containerMap,saveResults,containerList);
                response.whereClause = processSuccess(containerMap);
               	response.html = processErrors(containerMap,htmlBody);
                 
           
            responseList.add(response);
        }
        
        return responseList;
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
                        // Operation Failed
                        ACFS_Container__c containerDB = mapOfContainerIdTOContainer.get(sr.getId());
                        if(containerDB!=null){
                            Container container = containerMap.get(containerDB.Name);
                            if(container!=null){
                                //container.error += '\n'+Label.VBS_INPUT_STRING_NOT_CORRECT;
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
    private static List<Database.SaveResult> updateContainers(Map<String,Container> containerMap,List<ACFS_Container__c> containerList){
        List<ACFS_Container__c> containerListToUpdate = new List<ACFS_Container__c>();
        List<Database.SaveResult> saveResults = new List<Database.SaveResult>();
        
        if(containerList!=null && !containerList.isEmpty()){
            for(ACFS_Container__c containerDB : containerList){
                
                String containerName = containerDB.Name;    
                //containerDBNameList.add(containerName);
                Container container = containerMap.get(containerName);               
                if(container==null) container = new Container();
                containerDB.Port_Time_Slot_FROM_Date__c = setStringToDateFormat(container.fromDate);
                containerDB.Port_Time_Slot_FROM_Time__c = container.fromTime;
                containerDB.CC_Port_Time_Slot_FROM_Time__c = container.ccfromTime;
                containerDB.Port_Time_Slot_TO_Date__c =setStringToDateFormat(container.toDate); 
                containerDB.Port_Time_Slot_TO_Time__c = container.toTime;
                containerDB.CC_Port_Time_Slot_TO_Time__c = container.cctoTime;
                containerDB.Portref__c = container.portref;
                containerDB.VBS_Input_String__c = container.inputString;
                containerDB.VBS_Input_Last_Processed_Date_Time__c = System.now();
                containerListToUpdate.add(containerDB); 
            }
            
            
            
            if(!containerListToUpdate.isEmpty()){
                saveResults = Database.update(containerListToUpdate, false);
            }  
            
        }
       return  saveResults;
    }    
    private static void checkTerminalMatch(Map<String,Container> containerMap,List<ACFS_Container__c> containerList){
        
        if(containerList!=null && !containerList.isEmpty()){
            for(ACFS_Container__c containerDB:containerList ){
                String containerTerminal = String.isBlank(containerDB.Vessel_Schedule__r.ACFS_Code__c)?'':containerDB.Vessel_Schedule__r.ACFS_Code__c;
                Container container = containerMap.get(containerDB.Name);
                boolean isTerminalMatch = (container!=null && String.isNotBlank(container.terminal)) && containerTerminal.equalsIgnoreCase(container.terminal);
                if(!isTerminalMatch){
                    container.error += '<br>'+Label.VBS_TERMINAL_ID_MISMATCH;
                    container.hasError = true;
                    
                }
            }
        }
        
        
        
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
            
            container.error += !checkDateValid(container.fromDate)?'<br>'+LABEL.VBS_FROM_DATE_NOT_VALID:'';
            container.error += !checkDateValid(container.toDate)?'<br>'+LABEL.VBS_TO_DATE_NOT_VALID:'';
            container.error += !timeValid(container.fromTime)?'<br>'+LABEL.VBS_FROM_TIME_NOT_VALID:'';
            container.error += !timeValid(container.ccfromTime)?'<br>'+LABEL.VBS_CC_FROM_TIME_NOT_VALID:'';
            container.error += !timeValid(container.toTime)?'<br>'+LABEL.VBS_TO_TIME_NOT_VALID:'';
            container.error += !timeValid(container.cctoTime)?'<br>'+LABEL.VBS_CC_TO_TIME_NOT_VALID:'';
            container.error += !isPortRefValid(container.portref)?'<br>'+Label.VBS_PORT_REF_LENGTH_NOT_VALID:'';
            container.hasError = String.isNotBlank(container.error);
        }
        
        
    }
    
    private static boolean isPortRefValid(String portRef){
        return String.isNotBlank(portRef) && portRef.length()<=20;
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
        public String terminal;
        public String name;
        public String fromDate;
        public String toDate;
        public String fromTime;
        public String toTime;
        public String ccfromTime;
        public String cctoTime;
        public String portref;
        
        public String error='';
        public boolean hasError = false;
        public String inputString;
        public Id containerId = null;
        
    }
}