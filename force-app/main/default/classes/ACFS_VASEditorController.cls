public with sharing class ACFS_VASEditorController {
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getChargeCodes(String containerId){
        try {
            List<String> allocatedChargeCodes = new List<String>();
            List<Map<String, String>> deltaChargeCodes = new List<Map<String, String>>();
            
            for(VAS__c vas : [Select Id, Charge_Code__c from VAS__c where Container__c =: containerId]){
                allocatedChargeCodes.add(vas.Charge_Code__c);
            }
             
            List<String> pickListValuesList= new List<String>();
            List<Schema.PicklistEntry> picklistEntries = VAS__c.Charge_Code__c.getDescribe().getPicklistValues();
            for( Schema.PicklistEntry pickListVal : picklistEntries){
                if(!allocatedChargeCodes.contains(pickListVal.getValue()) ){
                    Map<String, String> valueMap = new Map<String, String>();
                    valueMap.put('label', pickListVal.getLabel());
                    valueMap.put('value', pickListVal.getValue());
                    deltaChargeCodes.add(valueMap);
                }
            } 

            return deltaChargeCodes;

        } catch (Exception e) {
            System.debug('Exception: '+e.getMessage());
            return null;
        }
    }

}