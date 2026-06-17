/**
 * @description       : 
 * @author            : TQDev
 * @group             : 
 * @last modified on  : 12-10-2020
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
 * Modifications Log 
 * Ver   Date         Author   Modification
 * 1.0   08-02-2020   TQDev   Initial Version
**/
//Add Static imports here
import isGuestUser from '@salesforce/user/isGuest';
import userId from '@salesforce/user/Id';
//import userName from '@salesforce/user/Username';
import formfactor from '@salesforce/client/formFactor';
//add custom modules here


//import <> from '@salesforce/resourceUrl/<>';
export {
    currentuser,
    formfactor,
    sortObject,
    reIndexList,
    doClone,
    unIndexList,
    getURLParam,
    getURLParameters,
    hours,
    minutes,
    currentUrl,
    getFormValidity,
    enableEdit,
    getCurrentCommunityPage,
    reduceErrors,
    isEmptyObject,
    getTimeSlotsList,
    groupBy
}

const getTimeSlotsList = ()=>{
    let timeSlots = []
    for(let i=5;i<24;i++){
        let j = i.toString();
        if(i<10) j = '0'+j; 
        timeSlots.push(j+':00');
    }
    for(let i=0;i<5;i++){
        let j = i.toString();
        if(i<10) j = '0'+j; 
        timeSlots.push(j+':00');
    }
    return timeSlots;
}

const isEmptyObject = (a) =>{
    return (typeof a === 'object') ? Object.keys(a).length === 0 : false;
}
/**
 * Reduces one or more LDS errors into a string[] of error messages.
 * @param {FetchResponse|FetchResponse[]} errors
 * @return {String[]} Error messages
 */
const reduceErrors = (errors) => {
    if (!Array.isArray(errors)) {
        errors = [errors];
    }

    return (
        errors
            // Remove null/undefined items
            .filter(error => !!error)
            // Extract an error message
            .map(error => {
                // UI API read errors
                if (Array.isArray(error.body)) {
                    return error.body.map(e => e.message);
                }
                // UI API DML, Apex and network errors
                else if (error.body && typeof error.body.message === 'string') {
                    return error.body.message;
                }
                // JS errors
                else if (typeof error.message === 'string') {
                    return error.message;
                }
                // Unknown error shape so try HTTP status text
                return error.statusText;
            })
            // Flatten
            .reduce((prev, curr) => prev.concat(curr), [])
            // Remove empty strings
            .filter(message => !!message)
    );
}

const doClone = (a) =>{
    return (typeof a === 'object') ?  JSON.parse(JSON.stringify(a)): a;
}
const currentuser = () => {
    return {
        isGuestUser,
        userId
    }
};

const minutes = () => {
    let tempList = [];
    for (let i = 0; i < 60; i++) {
        let j = i< 10 ? '0'+ i.toString(): i.toString();
        tempList.push({ label: j, value: j });
    }
    return tempList;
};
const hours = () => {
    let tempList = [];
    for (let i = 0; i < 24; i++) {
        let j = i< 10 ? '0'+ i.toString(): i.toString();
        tempList.push({ label: j, value: j });
    }
    return tempList;
};

const sortObject = (key, order) => {
    return function(a, b) {
        if (!a.hasOwnProperty(key) ||
            !b.hasOwnProperty(key)) {
            return 0;
        }

        const varA = (typeof a[key] === 'string') ?
            a[key].toUpperCase() : a[key];
        const varB = (typeof b[key] === 'string') ?
            b[key].toUpperCase() : b[key];

        let comparison = 0;
        if (varA > varB) {
            comparison = 1;
        } else if (varA < varB) {
            comparison = -1;
        }
        return (
            (order == 'desc') ?
            (comparison * -1) : comparison
        );
    }
};

const reIndexList = (currentList, customProperty) => {
    customProperty = (!customProperty || (customProperty == '')) ? 'tempKey' : customProperty;
    let temp = Object.assign([], currentList);
    temp.forEach((o, i) => {
        if (typeof o != 'object') {
            o = Object.assign({}, { 'value': o });
            o[customProperty] = i;
            temp[i] = o;
        } else {
            o[customProperty] = i;
        }
    });
    return temp;
}

const unIndexList = (currentList, customProperty) => {
    customProperty = (!customProperty || (customProperty == '')) ? 'tempKey' : customProperty;
    let temp = Object.assign([], currentList);
    temp.forEach((o, i) => {
        if (typeof o == 'object') {
            delete o[customProperty];
        }
    });
    return temp;
}

const getURLParam = (param) => {
    return (new URL(window.location.href)).searchParams.get(param);
}
const currentUrl = ()=>{
    return (new URL(window.location.href)).origin;
}

const getCurrentCommunityPage = () => {
    return window.location.pathname.split('/s/').pop();
}

const getURLParameters = () => {
    var params = {};
    // var search = location.search.substring(1);
    // if (search) {
    //     params = JSON.parse('{"' + search.replace(/&/g, '","').replace(/=/g, '":"') + '"}', (key, value) => {
    //         return key === "" ? value : decodeURIComponent(value)
    //     });
    // }
    for (let [p,v] of (new URL(window.location.href)).searchParams) {
        params[p] =v;
    }
    return params;
}


const getFormValidity = (template,dataid) => {
    let allValid = true;
    [...template.querySelectorAll('['+dataid+'=true]')].forEach(f => {
        if(f.reportValidity){
            if (!f.reportValidity()) {
                allValid = false;
            }
        }
    });
    return allValid;
}
const enableEdit = (template,enabled,dataid) => {
    [...template.querySelectorAll('['+dataid+'=true]')].forEach(f => {
        f.disabled = !enabled;
    });
}


// Accepts the array and key & group by key
const groupBy = (array, key) => {
    // Return the end result
    return array.reduce((result, currentValue) => {
    // If an array already present for key, push it to the array. Else create an array and push the object
    (result[currentValue[key]] = result[currentValue[key]] || []).push(
        currentValue
    );
    // Return the current iteration `result` value, this will be taken as next iteration `result` value and accumulate
    return result;
    }, {}); // empty object is the initial value for result object
};