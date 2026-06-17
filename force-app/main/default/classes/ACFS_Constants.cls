/**
 * @description       : Common Constant class
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 08-06-2022
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author	Modification
 * 1.0   11-16-2020   TQDev   	Initial Version
 * 2.0	 12-14-2020	 
**/
public class ACFS_Constants {
    
    public static final String ERROR_CESMETADATA_MISSING = 'Custom metadata record missing for event code.';
    public static final String ERROR_CESMETADATA_MOV_MISSING = 'Custom metadata record missing for movement code.';
    public static final String ERROR_CES_MISSING = 'Container Event Summary record missing.';
    public static final String ERROR_LOCATIONMETADATA_MISSING = 'Container Location mapping missing for event code and movement code.';
	public static final String CLASSNAME_CES_ERROR = 'ACFS_OrderContainerEventService';
    public static final String METHODNAME_CES_ERROR = 'updateContainerEventSummary'; 
    public static final String CLASSNAME_CONTAINER_ERROR = 'ACFS_ContainerService';
    public static final String CLASSNAME_STAGINGCON_ERROR = 'ACFS_StagingContainerService';
    public static final String CLASSNAME_PREORDER_ERROR = 'ACFS_PreorderService';
    public static final String CLASSNAME_USER_ERROR = 'ACFS_UserTriggerService';
    public static final String CLASSNAME_LINKEDO_ERROR = 'ACFS_LinkEdoAndContainerQueueable';
    public static final String METHODNAME_LINKEDO_ERROR = 'linkEDOWithContainer';
    public static final String METHODNAME_CONTAINER_ERROR = 'createContainerEventSummaryRecord';
    public static final String METHODNAME_USER_ERROR = 'processCommunityUserUpdate';
    public static final String METHODNAME_USER_FUTUREMETHOD_ERROR = 'updateCommunityContacts';
    public static final String EVENTCODE_PORTTIMESLOT_SET = '3310';
    public static final String EVENTCODE_PORTTIMESLOT_RESET = '3311';
    public static final String EVENTCODE_CARST = 'CARST';
    public static final String EVENTCODE_IMPORTPREADVICE = 'IMPORT PREADVICE';
    public static final String EVENTCODEDEV_PORTTIMESLOT_SET = 'WHARF_TIME_SLOT_BOOKING';
    public static final String EVENTCODEDEV_PORTTIMESLOT_RESET = 'WHARF_TIME_SLOT_CLEARED';
    public static final String EVENTCODEDEV_CARST = 'CARST';
    public static final String EVENTCODEDEV_IMPORTPREADVICE = 'IMPORT_PREADVICE';
    public static final String FIELDAPI_CES_PORTTIMESLOTFROM = 'Port_TimeSlot_From_Text__c';
    public static final String FIELDAPI_CES_PORTTIMESLOTTO = 'Port_TimeSlot_To_Text__c';
    public static final String FIELDAPI_CES_PORTREFNumber = 'Port_Reference_Number__c';
    public static final String FIELDAPI_CES_CUSTOMSTATUS = 'Latest_Customs_Status__c';
    public static final String FIELDAPI_1STOP_VESSELNAME = 'X1Stop_VesselName__c';
    public static final String FIELDAPI_1STOP_VESSELID = 'X1Stop_VesselId__c';
    public static final String FIELDAPI_1STOP_VOYAGENO = 'X1Stop_VoyageNo__c';
    public static final String OBJECTAPI_ACFSCONTAINER = 'ACFS_Container__c';
    public static final String OBJECTAPI_STAGING = 'Staging_Container__c';
    public static final String OBJECTAPI_PREORDER = 'Preorder__c';
    public static final String EVENTSOURCE_1STOP = '1Stop';
    public static final String EVENTSOURCE_MAXIMAS = 'Maximas';
    public static final String PICKLIST_VALUE_PREORDER = 'Preorder';
    public static final String PICKLIST_VALUE_STAGINGCON = 'StagingContainer';
    public static final String PICKLIST_VALUE_CONTAINER = 'SFContainer';
    public static final String PICKLIST_VALUE_EDOCONTAINER_LINKED = 'Linked';
    public static final String PICKLIST_VALUE_EDOCONTAINER_NONE = 'None Identified';
    public static final String PICKLIST_VALUE_EDOCONTAINER_MULTIPLE = 'Multiple Identified';
    public static final Set<String> FIELDAPI_USERCONTACT_LIST =  new Set<String>{'FirstName' , 'LastName' , 'Title' , 'MobilePhone' , 'Phone' , 'Email'};

    public static final String CUSTOMERRECORDTYPE = 'NationalCustomer';
    public static final String FFRECORDTYPE = 'Freight_Forwarder';
    public static final String SACCOUNT = 'Account';
    public static final String SACFSContainer = 'ACFS_Container__c';
    public static final String CUSPROFILE = 'ACFS Customer';
    public static final String FFPROFILE = 'Freight Forwarder';
    public static final String DCPROFILE = 'DC User';
    public static final String SYSADMINPROFILE = 'System Administrator';

    public static final String LOCATION_TYPE_CUSTOMER = 'Customer';
    
    public static final String CONTAINER_STATUS_REQUESTED = 'Requested';
    
     public static final String ADMINPS = 'Admin_Permission_Set';

     //AP-767 changes
     public static final String FIELDAPI_COMTRAC_DISCHARGEPORT = 'Comtrac_Discharge_Port__c';
     public static final String FIELDAPI_COMTRAC_VESSELNAME = 'Comtrac_Vessel_Name__c';
     public static final String FIELDAPI_COMTRAC_VESSELID = 'Comtrac_Vessel_ID__c';
     public static final String FIELDAPI_COMTRAC_VOYAGENO = 'Comtrac_Voyage__c';
   
     


    //30/Aug/2021: By Sirichandana : As Part Of Case Management, AP - 530 SUb Tasks.
    
    //Case subject Values used in ACFS_ContainerMissingInformationHandler Class
     public static final String SUBJECT_MISSING_INFO = 'Provide container details';
     public static final String SUBJECT_MISSING_HAZ = 'Upload hazardous document(s)';
     public static final String SUBJECT_MISSING_PACKING_LIST = 'Upload packing list / manifest';
     //Case Picklist Values for the field "Case Type"
     public static final String TYPE_JOB_REGISTRATION = 'Job Registration';
     public static final String TYPE_WHARF_COLLECTION = 'Wharf Collection';
     public static final String TYPE_AQIS = 'AQIS';
     public static final String TYPE_DELIVERIES = 'Deliveries';
     public static final String TYPE_COLLECTIONS = 'Collections';
     public static final String TYPE_CONTAINER_IN_YARD= 'Container In Yard';
     //Case updated Picklist Values for the std field "Priority"
     public static final String PRIORITY = 'Priority';
     public static final String HIGH_PRIORITY = 'High Priority';
     public static final String URGENT_ACTION_REQUIRED = 'Urgent Action Required';
     //Case Desciptions - 
     public static final String DESC_MISSING_INFO = 'Missing Info In Detail: ';
     //Case Origin -
     public static final String ORIGIN_AUTO_CREATED = 'Auto Created';
     //Case Status New
     public static final String STATUS_NEW = 'New';
     public static final String STATUS_CLOSED = 'Closed';
    //Ap 783
    public static final String SETTING_DelayedDeliveryYesterday = 'Containers_DelayedDeliveryYesterday';
        
        //AP-767 changes
        public static final String EVENTCODEDEV_ACTUALVESSELARRIVAL = 'ACTUALVESSELARRIVAL';
        public static final String EVENTCODEDEV_DISCHARGED = 'DISCHARGED';

         public static final String EVENTCODEDEV_DEHIRE = 'DEHIRE';
         public static final String EVENTCODEDEV_AQISHOLD = 'AQISHOLD';
          public static final String EVENTCODEDEV_STORAGESTART = 'STORAGESTART';
          public static final String EVENTCODEDEV_IMPAVAILABLE =  'IMPAVAILABLE';
          public static final String EVENTCODEDEV_GATEOUT =  'GATEOUT';
          public static final String EVENTCODEDEV_EXPPREADVICE =  'EXPPREADVICE';
          public static final String EVENTCODEDEV_GATEIN =  'GATEIN';
          
          



     
	//AP-977
	  public static String INFO = 'INFO';
      public static String DEBUG = 'DEBUG';
      public static String WARNING = 'WARNING';
      public static String ERROR = 'ERROR';
      public static String FATAL = 'FATAL';
    
    //AP-1027
    public static final String EVENTSOURCE_ACTIVITY = 'Activity';
}