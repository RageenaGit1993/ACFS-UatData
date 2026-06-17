/**
* @description       : Create 
* @author            : TQDev
* @TestClass		  : ACFS_ContainerServiceTest
* @group             : 
* @last modified on  : 10-18-2021
* @last modified by  : TQDev
* Modifications Log 
* Ver   Date         Author                               Modification
* 1.0   11-27-2020   TQDev   							Initial Version
* 2.0	 02-16-2020   TQDev								Update CES Timezone method
**/

public class ACFS_MilestoneService {
    
    
    /**
* @description : Generate unique Comtrac Reference Id
* @author : TQDev | 11-27-2020 
* @param : Trigger.new list
**/
    public static void updateRequiredDateGMTValues(List<Milestone__c> mileStones){

        Map<String , String> customerCodeProtocolMap = new Map<String,String>{
            'MAERSK' => 'HTTPS',
            'GEODIS' => 'HTTPS',
            'WOR' => 'HTTP',
            'ROHLIG' => 'SFTP', 
            'MONDIALE' => 'NA',  
            'HARDERS' => 'SFTP'
        };
         
        DateTime reqDateTime = null;
        for(Milestone__c mileStone : mileStones){
            if( mileStone.Event_Date_SF__c != null && mileStone.Is_DLV_Milestone__c){ // change to new field
                if(String.isNotBlank(mileStone.Required_Time_SF_Txt__c) && mileStone.Required_Time_SF_Txt__c.contains(':')){
                    String hh = mileStone.Required_Time_SF_Txt__c.substringBefore(':').trim();
                    String mm = mileStone.Required_Time_SF_Txt__c.substringAfter(':').trim();
                    mileStone.Event_Time_SF__c = Time.newInstance(Integer.valueOf(hh),Integer.valueOf(mm),00,00); 
                }else{
                    mileStone.Event_Time_SF__c = Time.newInstance(23,59,00,00);
                }
                reqDateTime = DateTime.newInstance(mileStone.Event_Date_SF__c, mileStone.Event_Time_SF__c);
                if(mileStone.Event_Date_Time_SF__c == null){
                    mileStone.Event_Date_Time_SF__c = reqDateTime;
                    mileStone.Event_Date_Time__c = reqDateTime;
                    mileStone.Required_DateTime__c = reqDateTime;
                    mileStone.Required_Date_Time_SF__c = reqDateTime;
                    
                }
                If(customerCodeProtocolMap.containsKey(mileStone.Customer_Code__c)){
                    mileStone.Protocol__c = customerCodeProtocolMap.get(mileStone.Customer_Code__c);
                }
                
            }
            
            
            if(String.isNotBlank(mileStone.TimeZone__c)){
                try{
                    Timezone tz = Timezone.getTimeZone(mileStone.TimeZone__c); 
                    Datetime dt = mileStone.Event_Date_Time_SF__c;
                    Datetime dtReqd = mileStone.Required_Date_Time_SF__c;

                    if (dt!=null){
                        String localTime = dt.format('yyyy-MM-dd HH:mm:ss:sss', mileStone.TimeZone__c);
                        String utcTime =  dt.format('yyyy-MM-dd HH:mm:ss:sss', 'Etc/GMT');
                        
                        integer offsetToUserTimeZone = tz.getOffset(dt) ;
                        
                        Long milliseconds = offsetToUserTimeZone;
                        Long mins = milliseconds / 60000;
                        Long hours = mins / 60;
                        Long remainingMins = mins - (hours * 60);
                        String totalTime = String.valueOf(hours) + ' hrs ' +  String.valueOf(remainingMins) +' mins';
                        System.debug('totalTime-' + totalTime); 
                       
                        mileStone.Event_Date_Time_Local__c = localTime;
                        mileStone.Event_Date_Time_UTC__c = utcTime;
                
                        mileStone.Time_Zone_Offset__c = String.valueOf(hours) + ':' +  String.valueOf(remainingMins);
                       
                    }
                    
                    if (dtReqd!=null){
                        String localTime = dtReqd.format('yyyy-MM-dd HH:mm:ss:sss', mileStone.TimeZone__c);
                        String utcTime =  dtReqd.format('yyyy-MM-dd HH:mm:ss:sss', 'Etc/GMT');
                        
                        integer offsetToUserTimeZone = tz.getOffset(dtReqd);
                        
                        Long milliseconds = offsetToUserTimeZone;
                        Long mins = milliseconds / 60000;
                        Long hours = mins / 60;
                        Long remainingMins = mins - (hours * 60);
                        String totalTime = String.valueOf(hours) + ' hrs ' +  String.valueOf(remainingMins) +' mins';
                        System.debug('totalTime-' + totalTime); 
                        
                        
                        mileStone.Required_Date_Time_Local__c = localTime;
                        mileStone.Required_Date_Time_UTC__c = utcTime;
                        
                        
                    }
                    
                    //Populate Event_Date_Time_SF_Text__c value usinf timezone offset
                    if(String.isNotBlank(mileStone.Time_Zone_Offset__c) && mileStone.Is_DLV_Milestone__c){
                        String timeZoneOffset = mileStone.Time_Zone_Offset__c;
                        if(reqDateTime != null){
                            if(timeZoneOffset.contains(':')){
                                DateTime requiredTimeTxtVal =  Datetime.valueOf(String.valueOf(reqDateTime)).addHours(Integer.valueOf(timeZoneOffset.substringBefore(':'))).addMinutes(Integer.valueOf(timeZoneOffset.substringAfter(':')));
                                String requiredDateTimeSFText = String.valueOfGMT(requiredTimeTxtVal).trim();
                                String formattedDateTimeSFText = requiredDateTimeSFText.replace(' ', 'T');
                                mileStone.Event_Date_Time_SF_Text__c = formattedDateTimeSFText;
                                
                            }else{
                                DateTime requiredTimeTxtVal =  Datetime.valueOf(String.valueOf(reqDateTime)).addHours( Integer.valueOf(timeZoneOffset));
                                String requiredDateTimeSFText = String.valueOfGMT(requiredTimeTxtVal).trim();
                                String formattedDateTimeSFText = requiredDateTimeSFText.replace(' ', 'T');
                                mileStone.Event_Date_Time_SF_Text__c = formattedDateTimeSFText;
                            
                            }
                             
                        }

                        if(mileStone.Customer_Code__c == 'HARDERS' && mileStone.IsEstimate__c == true && mileStone.Event_Code__c == 'DLV'){
                                mileStone.Event_Date_Time_SF_Text__c = mileStone.Event_local_text_field_formula__c;
                                String input = mileStone.Event_local_text_field_formula__c;

                               // Extract parts from dd/MM/yyyy HH:mm
                               String day   = input.substring(0, 2);
                               String month = input.substring(3, 5);
                               String year  = input.substring(6, 10);
                               String hour  = input.substring(11, 13);
                               String min   = input.substring(14, 16);

                               // Rebuild as yyyy-MM-dd HH:mm:ss:SSS
                               String output = year + '-' + month + '-' + day + ' ' + hour + ':' + min + ':00:000';
                               mileStone.Event_Date_Time_Local__c = output;
                                 }
                        
                    }
                    
                }Catch(Exception exp){
                    
                }
                
                
            }
        }
    }
    
}