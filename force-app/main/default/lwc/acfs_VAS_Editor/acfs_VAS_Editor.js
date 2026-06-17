import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { createRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import VAS_OBJECT from '@salesforce/schema/VAS__c';
import REMARKS_FIELD from '@salesforce/schema/VAS__c.Remarks__c';
import CONTAINER_FIELD from '@salesforce/schema/VAS__c.Container__c';
import CHARGE_CODE_FIELD from '@salesforce/schema/VAS__c.Charge_Code__c';
import DESCRIPTION_FIELD from '@salesforce/schema/VAS__c.Description__c';
import chargeCodes from "@salesforce/apex/ACFS_VASEditorController.getChargeCodes";

import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import CONTAINER_KEY_FIELD from '@salesforce/schema/ACFS_Container__c.CC_Container_Key__c';
const fields = [CONTAINER_KEY_FIELD];
//import getDescription from '@salesforce/apex/ACFS_VASEditorController.getDescription';

export default class Acfs_VAS_Editor extends LightningElement {
    @api recordId;
    //@track l_All_Types;
    @track TypeOptions;
    @track booleanRecordSaved=false
    @track vasList = [{
        container:'',
        chargeCode:'',
        remarks:'',
        description:''
    }];
    usedChargeCodes;

    @wire(getRecord, {
        recordId: "$recordId",
        fields
      })
      containerRec;

    @wire(chargeCodes, {containerId: '$recordId'})
    chargeCodes(value) {
        this.usedChargeCodes = value;
        // Destructure the provisioned value
        const { data, error } = value;
        if (data) {
            try {
                this.TypeOptions = data.map(option => {
                    return {
                        label: option.value,
                        value: option.label
                    };
                });
                console.log('Test');
                console.log(this.TypeOptions);
            } catch (error) {
                console.error('check error here', error);
            }
        } else if (error) {
            console.error('check error here', error);
        }
 
    }

    get containerKey() {
        return getFieldValue(this.containerRec.data, CONTAINER_KEY_FIELD);
    }
   /*@wire(getDescription, {})
    chargeDescription({ error, data }) {
        if (data) {
            console.log('Description --> '+data);
            this.chargeCodeDescription = data.map(option => {
                console.log('option.label --> '+option.label);
                console.log('option.value --> '+option.value);
                return {
                    label: option.label,
                    value: option.value
                };
            });


        }
        else if (error) {
            console.error(error);
        }
    }*/

    addRow() {
        this.vasList.push(JSON.parse(JSON.stringify(this.vasList)));
        console.log(' record Id'+ this.recordId);
    }

    addMore() {
        this.booleanRecordSaved = false;
        let aura = window["$" + "A"]; 
        aura.get('e.force:refreshView').fire();
        //this.TypeOptions = this.chargeCodes;
    }

    deleteRow(event) {
        var rowIndex = event.currentTarget.dataset.index;
        console.log('-------')
        console.log(this.vasList)
        console.log('$$$$$')
        console.log(rowIndex)
        if(this.vasList.length > 1) {
            this.vasList.splice(rowIndex, 1);
            this.index--;

        }else if(this.vasList.length == 1){
        this.vasList = [];
        this.index = 0;
        }
    }

    handleChange(event) {
        var rowIndex = event.currentTarget.dataset.index;
        if(event.target.name === 'chargeCode') {
            console.log('rowIndex '+event.currentTarget.dataset.index);

            var chargeCode = event.target.options.find(opt => opt.value === event.detail.value).label;
            var chargeCodeDescription = event.detail.value;
            console.log('log0 : '+chargeCodeDescription);
            console.log('log00 : '+chargeCode);

            this.vasList[rowIndex].chargeCode = chargeCode;
            this.vasList[rowIndex].description = chargeCodeDescription;
            this.vasList[rowIndex].container = this.recordId;

            console.log('VAS : '+JSON.stringify(this.vasList));

        } else if(event.target.name === 'remarks') {
            console.log('rowIndex '+rowIndex);
            this.vasList[rowIndex].remarks = event.target.value;
            this.vasList[rowIndex].container = this.recordId;
        }
    }


    handleSave() { 
        var emptyCheck = false; 
        console.log(this.containerKey);
        //console.log(this.container.data.fields.CC_Container_Key__c.value);
        for(let rowIndex in this.vasList) { 
            if(this.vasList[rowIndex].chargeCode == null ||
                this.vasList[rowIndex].remarks == null || 
                this.vasList[rowIndex].chargeCode == '' ||
                this.vasList[rowIndex].remarks == '') {
                emptyCheck = true;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: 'Please fill all empty fields',
                    variant: 'error',
                }));
                return false;
            } else {
                console.log('pass');
            }
        }
       
        if(emptyCheck === false) {
        const fields = {}; 
        for(let rowIndex in this.vasList) {
            fields[CONTAINER_FIELD.fieldApiName] = this.vasList[rowIndex].container;
            fields[CHARGE_CODE_FIELD.fieldApiName] = this.vasList[rowIndex].chargeCode;
            fields[REMARKS_FIELD.fieldApiName] = this.vasList[rowIndex].remarks;
            fields[DESCRIPTION_FIELD.fieldApiName] = this.vasList[rowIndex].description;
            console.log('this.containerKey --> '+this.containerKey);
            if (this.containerKey) {
                fields['Container_Key__c'] = this.containerKey;
                fields['External_Id__c'] = this.containerKey+'_'+this.vasList[rowIndex].chargeCode;
            }
           
            const recordInput = { apiName: VAS_OBJECT.objectApiName, fields};
            createRecord(recordInput)
            .then(result => {
                if(result !== undefined) { 
                    this.vasList[rowIndex].chargeCode = '';
                    this.vasList[rowIndex].remarks = '';
                    this.vasList[rowIndex].description = '';
                    /*this.dispatchEvent(new ShowToastEvent({
                        title: 'Success',
                        message: 'VAS created Successfully',
                        variant: 'success',
                    }));*/
                    this.booleanRecordSaved = true;
                    let aura = window["$" + "A"]; 
                    aura.get('e.force:refreshView').fire();
                    refreshApex(this.usedChargeCodes);
                }
            })
            .catch(error => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error creating record',
                    message: error.body.message,
                    variant: 'error',
                }));
            });
          }
       }
    }
}