trigger ExtractFileFromError on Error__c (before insert) {
	
    for(Error__c record : Trigger.new) {
        
        if(! String.isEmpty(record.Error_Details__c)){
        
        	if(record.Error_Details__c.contains('Process/ACT')){
               record.Activity_File_Name__c = 'ACT' + record.Error_Details__c.split('Process/ACT')[1].split('.xml')[0] + '.xml';
            
        	}
        	else 
            if(record.Error_Details__c.contains('order/ASN_')){
               record.ASN_File_Name__c = 'ASN_' + record.Error_Details__c.split('order/ASN_')[1].split('.xml')[0] + '.xml';
            
    		}
  		}  
        
    }
       
}