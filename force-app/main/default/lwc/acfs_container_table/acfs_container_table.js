/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-16-2020
 * @last modified by  : TQDev
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   11-23-2020   TQDev   Initial Version
**/
//LWC
import { LightningElement,api, track,wire } from 'lwc';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

//Custom
import CONTAINER_OBJECT from '@salesforce/schema/ACFS_Container__c';

//Static Resources
import papaparsejs from '@salesforce/resourceUrl/papaparse';
import tabulator from '@salesforce/resourceUrl/tabulator';
import momentjs from '@salesforce/resourceUrl/momentjs';
import * as utils from 'c/acfs_utils';

//Apexclasses
import getContainers from '@salesforce/apex/ACFS_ContainerScheduler.getContainers';
import getColumns from '@salesforce/apex/ACFS_ContainerScheduler.getColumns';
import updateContainers from '@salesforce/apex/ACFS_ContainerScheduler.updateContainers';

//Constants
const CONTAINER_DELIVERYSTATUS = 'Requested';
const CONTAINER_NUMBER_COLUMN = 'Container #';
const FILE_MIMETYPE_CSV = 'data:text/csv;charset=utf-8,';
export default class Acfs_container_table extends LightningElement {
    disableSave = false;
    datatable = {}; //Table Context
    pastedValues = '';
    showSaveModal = false;
    @api filterData;
    showTable= false; 
    @track selectedLocation = '';   
    containerRecords = [];  //sf container records
    showFieldsModal = false;    
    selectedFields = [];    //Store visible fields
    isLoading= false;
    missingContainers = '';
    missingContainersFromFileData= []; 
    missingContainersFromFile = '';
    deliveryDate = '';
    dateEditor = function(cell, onRendered, success, cancel, editorParams){
        //cell - the cell component for the editable cell
        //onRendered - function to call when the editor has been rendered
        //success - function to call to pass the successfuly updated value to Tabulator
        //cancel - function to call to abort the edit and return to a normal cell
        //editorParams - params object passed into the editorParams column definition property
    
        //create and style editor
        let editor = document.createElement("input");
    
        editor.setAttribute("type", "date");
    
        //create and style input
        editor.style.padding = "3px";
        editor.style.width = "100%";
        editor.style.boxSizing = "border-box";
    
        //Set value of editor to the current value of the cell
        editor.value = moment(cell.getValue(), "DD/MM/YYYY").format("YYYY-MM-DD")
    
        //set focus on the select box when the editor is selected (timeout allows for editor to be added to DOM)
        onRendered(function(){
            editor.focus();
            editor.style.css = "100%";
        });
    
        //when the value has been set, trigger the cell to update
        function successFunc(){
            success(moment(editor.value, "YYYY-MM-DD").format("DD/MM/YYYY"));
        }
    
        editor.addEventListener("change", successFunc);
        editor.addEventListener("blur", successFunc);
    
        //return the editor element
        return editor;
    }

    get isSelectedTimeSlotHourly(){
        return (this.filterData.selectedTimeSlot === 'Hourly');
    }

    get timeSlotOptions(){
        let tsList = [{label:'',value:''}];
        if(this.filterData && this.filterData.selectedTimeSlot === 'Hourly'){
            utils.getTimeSlotsList().forEach((t)=>{
                tsList.push({ label:t, value: t });
            });
            return tsList;
        }
        return [
            {label:'',value:''},
            { label: 'AM', value: 'AM' },
            { label: 'PM', value: 'PM' }
        ];
    }
    get showPasteArea(){
        return (this.filterData.selectedRequestType === "Copy Paste");
    }
    get showFileUpload(){
        return (this.filterData.selectedRequestType === "File Upload");
    }
    connectedCallback() {
        this.isLoading = true;
        //this.selectedLocation = this.filterData.selectedLocation;
        Promise.all([
            getColumns({ objectApiName: CONTAINER_OBJECT.objectApiName }),
            loadScript(this,papaparsejs),
            loadScript(this,momentjs),
            loadScript(this,tabulator+'/tabulator.min.js'),
            //loadStyle(this,tabulator+'/tabulator.min.css'),
            loadStyle(this,tabulator+'/tabulator_materialize.min.css'),
        ])
        .then((results) => {
            this.deliveryDate = moment(this.filterData.selectedDeliveryDate).format("DD/MM/YYYY");
            this.updateColumnsMetadata(results[0]);
            if(this.showPasteArea || this.showFileUpload){
                this.updateTemplateData();
                return Promise.resolve();
            }
            return getContainers({deliveryLocationId:this.filterData.selectedLocation})
        })
        .then((containerResult)=>{
            this.updateFieldsList();
            this.initDataTable();
            if(this.showPasteArea || this.showFileUpload){
                return;
            }else{
                this.containerRecords = JSON.parse(containerResult);
                this.datatable.replaceData(this.constructData(this.datatable.getColumnDefinitions()));
            }
        })
        .catch(error => {
            this.showError('unable to get records')
            console.error(utils.doClone(error));            
        })
        .finally(()=>{
            this.isLoading = false;
        })
    }
    updateTemplateData(){
        let colNames = [];
        let headers = []; 
        this.columnsMeta.forEach((c)=>{
            colNames.push(c.Label);
        }); 
        headers.push(colNames); 
        this.templateData = FILE_MIMETYPE_CSV+encodeURIComponent(Papa.unparse(headers));
    }
    updateColumnsMetadata(columnResult){
        let columnsInfo = JSON.parse(columnResult);
        this.columnsMeta = JSON.parse(columnsInfo.columnsList);
        let columnsInfoPicklist = JSON.parse(columnsInfo.picklistMap);
        this.columnsMeta.forEach((col)=>{
            if(columnsInfoPicklist[col.FieldAPI__c]){
                col.picklist = {'':''};
                Object.entries(columnsInfoPicklist[col.FieldAPI__c]).reverse().forEach((fe)=>{
                    col.picklist[fe[0]] = fe[1]; 
                });
            }
        });
    }
    updateFieldsList(){
        this.fieldsList = [];
        this.requiredFields = [];
        this.columnsMeta.forEach((col)=>{
            this.fieldsList.push({label:col.Label,value:col.FieldAPI__c});
            if(col.Display__c == 'Required'){
                this.requiredFields.push(col.FieldAPI__c);
            }
        });
        
    }
    getColumnMeta(fieldAPI){
        return this.columnsMeta.filter((c)=>{return c.FieldAPI__c == fieldAPI})[0];
    }
    initDataTable(){

        let tableConfig = {};
        tableConfig.persistence={
            sort: true, //persist column sorting
            filter: true, //persist filter sorting
            group: true, //persist row grouping
            page: false, //persist page
            columns: true, //persist columns
        };
        tableConfig.history=false;   //preserve history?
        tableConfig.persistence=false;   //store config ?
        tableConfig.headerVisible = true;
        tableConfig.height='100%';  //table height
        tableConfig.layout="fitDataFill", 
        tableConfig.pagination="local"; //user local storage for pagination
        tableConfig.paginationSize=10;  // rows per page
        tableConfig.paginationSizeSelector=[10,20,30,50,80,100]; // rows per page selector
        tableConfig.movableColumns=true; // move columns?
    
        //Handle Row Click
        tableConfig.rowClick=function(e, row){ 
            console.log("Row Id" + row.getData().id);
        };
        //Handle Row Select
        tableConfig.rowSelectionChanged=((data, rows)=>{
            this.disableSave = !(data.length);
        });
        
        let columns = [ 
            {  
                formatter:"rowSelection", 
                titleFormatter:"rowSelection", 
                hozAlign:"left", 
                headerSort:false,
                cellClick:(e, cell)=>{cell.getRow().toggleSelect();}
           }  
        ];

        tableConfig.columns = columns;
        this.selectedFields = [];
        this.fieldsList.forEach((field,i)=>{
            let col = this.getColumnMeta(field.value);
            let isReadOnly  = (col.Display__c === 'Readonly');
            //let isHidden  = (col.Display__c == 'Unselected');
            let isDefaultChecked = col.DefaultChecked__c;
            let isRequired = (col.Display__c == 'Required');
            let tCol = {};
            tCol.title = field.label;
            tCol.field = field.value;
            tCol.headerFilter = true;
            if(!this.isSelectedTimeSlotHourly && (field.value === 'Required_Time__c')){
                isReadOnly = true;
                tCol.headerFilter = false;
            }
            tCol.visible = (isRequired || isDefaultChecked);
            if(isReadOnly){
                tCol.editor = false;
            }else{
                //TODO - datetime-local
                switch(col.DataType__c){
                    case 'picklist': tCol.editor = 'select';
                                tCol.headerFilterParams = {values: col.picklist};
                                //tCol.headerFilterParams.values['']='';
                                tCol.editorParams = {values: col.picklist};  
                                break;
                    case 'date': tCol.editor = this.dateEditor;
                                break;
                    case 'number': tCol.editor = 'number';
                                break;
                    case 'checkbox': tCol.editor = 'tickCross';
                                break;
                    case 'textarea': tCol.editor = 'textarea';
                                break;
                    default:tCol.editor = 'input';
                }
            }
            if(tCol.visible){   this.selectedFields.push(field.value);  }   //preselect fields to display
            tableConfig.columns.push(tCol);

        });
        
        //tableConfig.data =[];

        //Construct Table on the specified div.  
        let tableEle =  this.template.querySelector('div.datatable');
        this.datatable = new Tabulator(tableEle, tableConfig); 
    }

    constructData(columns){
 
        this.containerData = [];
        this.containerRecords.forEach((record,i)=>{
            let c = {};
            //c.attributes = utils.doClone(record.attributes); //sObject
            c.id = record.Id;   //datatableID
            c.Id = record.Id;   //sfID
            //Fields to consider
            columns.forEach((col)=>{
                if(col.field){
                    c[col.field] = record[col.field];
                }
            });
            this.containerData.push(c);
        });
        return this.containerData;
    }

    handleFieldsModal(e){
        switch(e.target.name){
            case 'showFields':  this.showFieldsModal = true;
                                break;
            case 'hideFields':  this.showFieldsModal = false;
                                break;
            case 'applyFields': this.showFieldsModal = false;
                                this.updateSelectedFieldsTable();
                                break;
            case 'clearFields': this.selectedFields = [];
                                break;
            default:
        }
    }

    updateSelectedFieldsTable(){
        let hiddenCols = [];
        this.fieldsList.forEach((f)=>{
            let fieldName = f.value;
            let colName = this.selectedFields.filter((s)=>{
                return (s == fieldName);
            })[0];
            if(colName){ 
                this.datatable.showColumn(fieldName);
            } else{
                this.datatable.hideColumn(f.value);
                hiddenCols.push(fieldName);
            }    
        });
        let cols = this.datatable.getColumnDefinitions();
        let sortedCols = [];
        [...this.selectedFields].forEach((fieldName)=>{
            let col = cols.filter((col)=> {return (col.field === fieldName);})[0];
            col.visible = true;
            sortedCols.push(col);
        });
        [...hiddenCols].forEach((fieldName)=>{
            let col = cols.filter((col)=> {return (col.field === fieldName);})[0];
            col.visible = false;
            sortedCols.push(col);
        });
        sortedCols.unshift(cols[0]);
        this.datatable.setColumns(sortedCols);
    }
    handleFileParse(e){
        this.missingContainersFromFile = [];
        let fileContents = e.detail.data;
        if(!fileContents.length){
            this.showError('empty / invalid file');
            return;
        }
         
        let containerNumbers = fileContents.map((d)=>{return d[CONTAINER_NUMBER_COLUMN];});
        if(!containerNumbers.length){
            this.showError(CONTAINER_NUMBER_COLUMN+' not present or empty');
            return;
        }
        this.isLoading = true;
        //split lines to rows
        getContainers({ deliveryLocationId:this.filterData.selectedLocation,
            containerNumbers:containerNumbers})
        .then((containerResult)=>{
            let availableContainers = JSON.parse(containerResult);
            if(!availableContainers.length){
                return Promise.reject();
            }
            this.containerRecords = fileContents.filter((c)=>{
                 if(availableContainers.filter((ac)=>{
                     return (ac.Name === c[CONTAINER_NUMBER_COLUMN])
                 }).length){
                     return true;
                 }else{
                    this.missingContainersFromFile.push(c);
                 }
            });
            this.containerRecords.forEach((c,i)=>{
                c.Id = availableContainers[i].Id;
                c.attributes = utils.doClone(availableContainers[i].attributes);
                this.columnsMeta.forEach((col)=>{
                    if(c[col.Label]){
                        c[col.FieldAPI__c] = c[col.Label];
                        delete c[col.Label];
                    }
                })
            })
            if(this.missingContainersFromFile.length){
                this.missingContainersFromFileData = FILE_MIMETYPE_CSV +encodeURIComponent(Papa.unparse(this.missingContainersFromFile));        
            }
            this.datatable.replaceData(this.constructData(this.datatable.getColumnDefinitions()));
        })
        .catch(error => {
            this.showError('unable to get records');
            console.error(utils.doClone(error));            
        })
        .finally(()=>{
            this.isLoading = false;
        })
    }
    handlePaste(e){
        this.selectedTimeSlot = '';
        this.missingContainers = '';
        //Get clipboard data
        let containerNumbers = e.clipboardData.getData('text');
        //clear pasted contents
		setTimeout(function(){
            this.template.querySelector('p.paste-area').innerText = '';
        }.bind(this), 1);
        this.isLoading = true;
        //split lines to rows
        getContainers({ deliveryLocationId:this.filterData.selectedLocation,
                        containerNumbers:containerNumbers.split('\r\n')})
        .then((containerResult)=>{
            this.containerRecords = JSON.parse(containerResult);
            if(!this.containerRecords.length){
                return Promise.reject('No records');
            }
            let missedList = [];
            
            
            let containerNumbersPresent = this.containerRecords.map((c)=>{return c.Name;});
            containerNumbers.split('\r\n').forEach((cn)=>{
                 if(containerNumbersPresent.filter((cp)=>{return cp === cn;}).length){
                    missedList.push(cn);
                 }
             })
             this.missingContainers = (missedList.length) ? missedList.toString() : '';
             this.datatable.replaceData(this.constructData(this.datatable.getColumnDefinitions()));
        })
        .catch(error => {
            this.showError('unable to get records');
            console.error(utils.doClone(error)); 
            this.missingContainers = containerNumbers;           
        }).finally(()=>{
            this.isLoading = false;
        })
        
    }
    handleSubmit(e){
        this.showSaveModal = true;
    }
    handleCancel(e){
        this.showSaveModal = false;
    }
    showError(message){
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: message,
            variant: 'error',
        }));
    }
    handleConfirm(e){
        this.showSaveModal = false;
        this.isLoading = true;
        let recordsToSave = utils.doClone(this.datatable.getSelectedData());
        recordsToSave.forEach((r)=>{
            r['Scheduling_Status__c'] = CONTAINER_DELIVERYSTATUS;
            r['Required_Date__c'] = this.filterData.selectedDeliveryDate;   //attach date
            if(!this.isSelectedTimeSlotHourly){
                r['Required_Time__c'] == this.filterData.selectedTimeSlot;
            }
            delete r.id;    //remove unused attributes
        });
        updateContainers({containerData:JSON.stringify(recordsToSave)})
        .then((result)=>{
            console.log('SAVED');
            let replacedData = [];
            this.datatable.getData().forEach((cd)=>{
                let sd = this.datatable.getSelectedData().filter((s)=>{return s.Id == cd.Id;})[0];
                if(!sd){
                    replacedData.push(cd);
                }
            });
            this.datatable.replaceData(replacedData);

            this.dispatchEvent(new CustomEvent("refresh"));
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Records Saved :'+recordsToSave.length,
                variant: 'success',
            }));
            this.isLoading = false ;
        })
        .catch((error)=>{
            console.error(utils.doClone(error));
            this.showError('Error saving selected records');
            this.isLoading = false ;
        });
    }
    handleBack(e){
        this.dispatchEvent(new CustomEvent("back", {detail:utils.doClone(this.filterData)}));
    }
    handleChange(e){
        if(e.target.name === 'fieldsToDisplay'){
            this.selectedFields = e.detail.value;
            return;
        }
        if(e.target.name === 'timeSlot'){
            this.selectedTimeSlot = e.detail.value;
            let data = this.datatable.getData();
            if(!data) return;
            data.forEach((d)=>{
                d.Required_Time__c = this.selectedTimeSlot;
            });
            this.datatable.replaceData(data);
            
        }
    }
}