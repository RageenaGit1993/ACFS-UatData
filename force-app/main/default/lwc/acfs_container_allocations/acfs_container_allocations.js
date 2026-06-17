/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-10-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   12-01-2020   TQDev   Initial Version
**/
import { LightningElement,api,wire,track} from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getDeliveryAllocations from '@salesforce/apex/ACFS_ContainerScheduler.getDeliveryAllocations';
import * as utils from 'c/acfs_utils';

export default class Acfs_container_allocations extends LightningElement {
    @track selectedLocation = '';
    @api filterData
    locationData = {}
    timeSlots = [];
    isLoading= true;
    
    get locationName(){
        return (this.locationData) ? this.locationData.Name :'';
    } 
    toggleLoading(){
        this.isLoading = !this.isLoading;
    }
    
    connectedCallback(){
        this.selectedLocation = this.filterData.selectedLocation;
        this.selectedTimeSlot = this.filterData.selectedTimeSlot;
    }
    @wire(getDeliveryAllocations,{deliveryLocationId:'$selectedLocation'})
    wiredLocationDetails(result){
        this.allocationData = result;
        this.locationData = {};
        if (result.data) {
            this.parseAvailabilty(result.data);
        } 
        if (result.error) {
            console.error(utils.doClone(result.error));
        }
        this.toggleLoading();
    }
    parseAvailabilty(data){
        //Required_Time__c: "05:00", allocationCount: 2
        //X10_00_Pre_Allocation__c
        this.timeSlots = [];
        let allocationTimes = [];
        let result = JSON.parse(data);
        let allocations = JSON.parse(result.allocations);
        this.locationData = JSON.parse(result.location)[0];
        utils.getTimeSlotsList().forEach((ts)=>{
            let allocated = this.locationData['X'+ts.split(':')[0]+'_00_Pre_Allocation__c'];
            allocated = (allocated) ? allocated : 0;
            let allocationsCount =  allocations.filter((f)=>{return (f.Required_Time__c=== ts);});
            let accepted = (allocationsCount.length)? allocationsCount[0].allocationCount:0;
            allocationTimes.push({
                time:ts,
                allocated:allocated,
                accepted:accepted,
                available:allocated-accepted
            });
        });
        
        if(this.selectedTimeSlot === 'Hourly'){
            this.timeSlots = utils.doClone(allocationTimes);
        }else{
            let amTime = {
                time:'AM',
                allocated:0,
                accepted:0,
                available:0
            },
            pmTime = {
                time:'PM',
                allocated:0,
                accepted:0,
                available:0
            },
            allocated =0, 
            accepted = 0;
            allocationTimes.forEach((a,i)=>{
                if(i==12){
                    allocated =0;
                    accepted=0;
                }
                allocated += a.allocated;
                accepted += a.accepted;
                if(i<12){
                    amTime.allocated = allocated;
                    amTime.accepted = accepted;
                    amTime.available = allocated - accepted;
                }
                else{
                    pmTime.allocated = allocated;
                    pmTime.accepted = accepted;
                    pmTime.available = allocated - accepted;
                }
            });
            this.timeSlots.push(amTime);
            this.timeSlots.push(pmTime);

        }
    }
    @api
    updateAllocations(){
        this.toggleLoading();
        refreshApex(this.allocationData);
    }
}