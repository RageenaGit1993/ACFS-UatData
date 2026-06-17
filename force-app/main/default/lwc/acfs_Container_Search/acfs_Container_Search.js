import { LightningElement, track, api } from 'lwc';
import getContainerData from '@salesforce/apex/ACFS_BulkContainerDocumentUpload.getContainerData';
import {ShowToastEvent} from "lightning/platformShowToastEvent";

export default class Acfs_Container_Search extends LightningElement {

    @track searchField;

    @track isContainerSelected = false;
    @track toggleSwitch = true;
    @track selectedIDs=[];
    @track isLoading = false;

    @track
    defaultFields = [
        {label: "Container", value: "Name"},
        {label: "Customer Reference", value: "Customer_Reference__c"},
        {label: "OceanBLNo", value: "OceanBLNo__c"},
        {label: "MT Release", value: "MT_Release__c"}
    ];

    searchKey = '';

    @track containers;
    @track preSelected=[];
    @track recordId;

    @api icon;
    @track contentDocumentIds;
    @track docIds =[];

    flowApiName = "Bulk_file_Upload_on_Containers"; // api name of your flow      

    get flowInputVariables() {
        return [
            {
                name: "recordId",
                type: "String",
                value: this.recordId,
            },
           {
                name: "varSelectedOtherContainers",
                type: "String",
                value: this.selectedIDs.toString(),
            },
        ];
    }

    //This Funcation will get the value from Text Input.
    handelSearchKey(event){
        this.searchKey = event.target.value;
    }

    //This funcation will fetch the Container Name on basis of searchkey
    SearchContainerHandler(){
        this.isLoading = true;
        //call Apex method.
        getContainerData({searchField: this.searchField,textkey: this.searchKey})
        .then(result => {
                
                this.containers = result.lstDataTableData;
                this.cols = result.lstDataTableColumns;

                console.log('cols --> '+JSON.stringify(this.cols));
                console.log('Container Length --> '+this.containers.length);                

                let tempConList = []; 
            
                this.containers.forEach((record) => {
                    let tempConRec = Object.assign({}, record);  
                    tempConRec.ContainerURL = '/' + tempConRec.Id;
                    tempConList.push(tempConRec);                    
                });

                this.containers = tempConList;

                if(this.containers.length == 1){
                    const my_ids = [];
                    my_ids.push(this.containers[0].Id);
                    this.preSelected = my_ids;
                    console.log('preSelected --> '+this.preSelected);
                    this.recordId = this.containers[0].Id;
                    this.isContainerSelected = true;
                    console.log('this.recordId -->'+ this.recordId);
                }
                this.isLoading = false;    
        })
        .catch( error=>{
            this.containers = null;
        });

    }

    handleFieldChange(event) {
        console.log('fields --> '+this.defaultFields);
        this.searchField = event.detail.value;
    }

    get searchFields() {
        console.log('searchFields --> '+this.defaultFields);
        return this.defaultFields;
    }

    handleRowSelection(event){

        this.toggleSwitch = !this.toggleSwitch;

        const selectedRows = event.detail.selectedRows;
        const selectedIDoos = [];

        this.isContainerSelected = false;

        // Display that fieldName of the selected rows
        for (let i = 0; i < selectedRows.length; i++) {
            console.log("You selected: " + selectedRows[i].Id);
            selectedIDoos.push(selectedRows[i].Id);
        }
        
        console.log('selectedIDoos --> '+selectedIDoos);
        this.selectedIDs = selectedIDoos;
        if(this.selectedIDs.length > 0){
            this.isContainerSelected = true;
            this.recordId = this.selectedIDs[0];
            this.selectedIDs.splice(0, 1);
        }/*else{
            this.isContainerSelected = false;
        }*/
        console.log('recordId --> '+this.recordId);
        console.log('selectedIDs --> '+this.selectedIDs);
    }

    // do something when flow status changed
	handleFlowStatusChange(event) {
		console.log("flow status", event.detail.status);
		if (event.detail.status === "FINISHED") {
			this.dispatchEvent(
				new ShowToastEvent({
					title: "Success",
					message: "Document Uploaded Successfully",
					variant: "success",
				})
			);
		}
	}
}