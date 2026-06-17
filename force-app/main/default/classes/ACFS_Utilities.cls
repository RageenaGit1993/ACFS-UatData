/**
 * @description       : Utility methods
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-14-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author                               Modification
 * 1.0   11-27-2020   TQDev   							  Initial Version
**/
public class ACFS_Utilities {

    
	/**
    * @description : Generate Unique Id 
    * @author : TQDev | 11-26-2020 
    * @param : Container Number from PreOrder or Staging Container or Container
    **/
    public static String getUUID(String ContainerNo)
	{
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        String guid = h.SubString(0,8)+ '-' + ContainerNo + '-' + h.SubString(8,16);
        system.debug(guid);
        return guid;
    }
    
    /**
    * @description : Generate Unique Id For ContainerNumber, Customer Code For TestClass
    * @author : TQDev | 12-08-2020 
    * @param : Number of Characters
    **/
    public static String getUniqueChars(Integer noOfChars)
	{
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        String guid = h.SubString(0,noOfChars);
        system.debug(guid);
        return guid;
    }

    public static list<Schema.DescribeFieldResult> getFieldDescribeList(string sObjectName){
		Map<String, Schema.SObjectField> fields = Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap();
        list<Schema.DescribeFieldResult> fieldDescribes = new list<Schema.DescribeFieldResult>();
        for(Schema.SObjectField fieldRef : fields.values()) {
            fieldDescribes.add(fieldRef.getDescribe());
        }
        return fieldDescribes;
    }
    
    public static string getAllFields(string sObjectName){
        return string.join(new list<String>(Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap().keyset()),',');
    }
    
	public static string getAllParentFields(string parentObjectName,string parentFieldApi){
        list<String> parentObjectFields = new list<String>();
        for(string s: Schema.getGlobalDescribe().get(parentObjectName).getDescribe().fields.getMap().keyset()){
           parentObjectFields.add(parentFieldApi+'.'+s);
        }
        return string.join(parentObjectFields,',');
    }
    
    public static list<String> getFieldsByType(String sObjectName,String fieldType){
        List<String> fields = new List<String>();
        Map<String,Schema.SObjectField> fieldMap = Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap();
        for(String  fieldName : fieldMap.keySet()){ 
            if(fieldType.equalsIgnoreCase(fieldMap.get(fieldName).getDescribe().getType().name().toUpperCase())){
                fields.add(fieldName) ; 
            }
        }
        return fields;
    }
    
    /**
    * @description : Method to check if field value is changed
    * @author : TQDev | 14-12-2020 
    * @param : Field API Name List, Trigger.NewMap, Trigger.OldMap , IsDelete
    **/
    public static Map<Id, Boolean> isRecordFieldChanged(Set<String> fieldNameList, Map<Id, SObject> mapNewRecords, Map<Id, SObject> mapOldRecords, Boolean isDelete) {
        Map<Id, Boolean> mapRecordChanged = new Map<Id, Boolean>();
        if(isDelete) {
          for(Id oldRec :mapOldRecords.keySet()) {
            mapRecordChanged.put(oldRec, true);
          }
        }else {
          	for(Id newRecId :mapNewRecords.keySet()) {
                SObject newRec = mapNewRecords.get(newRecId);
                SObject oldRec = null; 
                if(mapOldRecords != null){
                    oldRec = mapOldRecords.get(newRecId);
                }
            
                mapRecordChanged.put(newRecId, false);
                
                for(String fieldName : fieldNameList) {
                  if(oldRec == null) { // insert,'oldRec' will be null
                    if(newRec.get(fieldName) != null) { 
                      mapRecordChanged.put(newRecId, true);
                      break;
                    }
                  } else {
                    if(newRec.get(fieldName) != oldRec.get(fieldName)) { 
                      mapRecordChanged.put(newRecId, true);
                      break;            
                    }
                  }
            	}
          	}
        }    
    	return mapRecordChanged;
  }
    
    /*******************************************************************
    Purpose     : get the PickList values from the Object's picklist field
    Parameters  : Object API Name,File API Name
    Returns     : list of String containg picklist values
    ********************************************************************/
    public static map<String,String> getPicklistValues(String objectName,String picklistFieldName) {
        map<String,String> picklistMap = new map<String,String>();
        for(Schema.PicklistEntry p :Schema.getGlobalDescribe().get(objectname).getDescribe().fields.getMap().get(picklistFieldName).getDescribe().getPicklistValues())
        {
                picklistMap.put(p.getlabel(),p.getvalue());
		}
        return picklistMap;
    }
    
    //Resolve generic parent field to value
    //example 'select User.Profile.Name from user'
    //usage - (user record, 'User.Profile.Name') returns user.profile.name
    //return Object
    public static Object getValue(SObject record, String path) {
        try {
            SObject temp = record;
            String[] parts = path.split('\\.');
            while(parts.size() > 1) {
                temp = temp.getSObject(parts.remove(0));
            }
            return temp.get(parts[0]);
        } catch(Exception e) {
            return null;
        }
    }
}