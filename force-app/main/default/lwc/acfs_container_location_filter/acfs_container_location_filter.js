/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-16-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   11-26-2020   TQDev   Initial Version
**/
import { LightningElement,track,api ,wire} from 'lwc';
import * as utils from 'c/acfs_utils';
import getLocations from '@salesforce/apex/ACFS_ContainerScheduler.getLocations';

export default class Acfs_container_location_filter extends LightningElement {
    dateDisabled = true;
    locationDisabled = true;
    @api filterData;
    nextButtonDisabled = true;
    locationOptions = [];
    @track selectedState = '';
    isLoading =false;

    @wire(getLocations, { stateCode: '$selectedState' })
    wiredLocations({ error, data }) {
        this.locationOptions = [];
        this.isLoading = false;
        if (data) {
            let locations = JSON.parse(data);
            locations.forEach(loc => {
                this.locationOptions.push({label:loc.Name,value:loc.Id})
            });
        } else if (error) {
            console.error(utils.doClone(error));
        }
    };

    get minDate(){
        let today = new Date();
        today.setDate(today.getDate() + 1);
        return today.toISOString();
    }
    get maxDate(){
        let today = new Date();
        today.setDate(today.getFullYear() + 1);
        return today.toISOString();
    }

    get requestTypeOptions(){
        return [
            { label: 'Schedule List', value: 'Schedule List' },
            { label: 'Copy Paste', value: 'Copy Paste' },
            { label: 'File Upload', value: 'File Upload' }
        ];
    }
    get timeSlotOptions(){
        return [
            { label: 'AM', value: 'AM' },
            { label: 'PM', value: 'PM' },
            { label: 'Hourly', value: 'Hourly' }
        ];
    }
    get stateOptions(){
        return [
            { label: 'NSW', value: 'NSW' },
            { label: 'VIC', value: 'VIC' },
            { label: 'QLD', value: 'QLD' },
            { label: 'WA', value: 'WA' },
            { label: 'SA', value: 'SA' },
        ];
    }
    handleChange(e){
        let fieldName = e.target.name;
        let fieldVal = e.target.value;
        switch(fieldName){
            case 'states':  this.selectedState = fieldVal;
                            this.isLoading = true;
                            this.locationDisabled = false;
                            break;
            case 'location':    this.selectedLocation = fieldVal;
                                this.dateDisabled = false;
                            break;
            case 'deliveryDate': this.selectedDeliveryDate = fieldVal;
                            break;
            case 'requestType': this.selectedRequestType = fieldVal;
                                break; 
            case 'timeSlot': this.selectedTimeSlot = fieldVal;
                                break;    
                                                    
            default:break;
        }
        this.nextButtonDisabled = !((this.selectedState) && (this.selectedLocation) &&(this.selectedDeliveryDate) && (this.selectedRequestType) && (this.selectedTimeSlot));
    }
    handleNext(e){
        let filteredData = {};
        filteredData.selectedTimeSlot = this.selectedTimeSlot;
        filteredData.selectedRequestType = this.selectedRequestType;
        filteredData.selectedDeliveryDate = this.selectedDeliveryDate;
        filteredData.selectedLocation = this.selectedLocation;
        filteredData.selectedState = this.selectedState;
        filteredData.selectedLocationName = this.locationOptions.filter((l)=>{return l.value == this.selectedLocation})[0].label;
        this.dispatchEvent(new CustomEvent("next", {detail:filteredData}));
    }
    
}