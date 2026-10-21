import QtQuick

import org.kde.kitemmodels

import '../code/states.mjs' as States

KSortFilterProxyModel {
    enum Visibility {
        Full = 1,
        Compact = 2,
        WithValue = 4
    }
    property int filterItems: 0
    filterRowCallback: row => {
        const { display: d, state } = sourceModel.get(row)
        return d & filterItems && !(d & DisplayFilterModel.WithValue && States.NO_VALUE_STATES[state])
    }
}