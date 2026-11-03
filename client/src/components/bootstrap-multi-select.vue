<template>
  <div class="container">
    <label class="form-label" v-if="label" :for="$attrs['id']">{{ label }}</label>
    <div class="position-relative">
      <div class="form-control d-flex flex-wrap align-items-center multi-select-wrapper">
        <span
          v-for="option in selectedOptions"
          :key="option[valueField]"
          class="badge bg-info text-white me-1 mb-1 d-flex align-items-center"
          style="gap: 8px"
        >
          {{ option[displayField] }}
          <button
            type="button"
            class="btn-close btn-close-white"
            @click.prevent.stop="removeOption(option)"
            style="font-size: 0.6rem"
            aria-label="Remove"
          ></button>
        </span>
        <input
          :id="$attrs['id']"
          type="text"
          v-model="searchQuery"
          class="border-0 flex-grow-1"
          :placeholder="placeholder"
          @focus="isOpen = true"
          @blur="onBlur"
          @keydown.down.prevent="navigateOptions(1)"
          @keydown.up.prevent="navigateOptions(-1)"
          @keydown.enter.prevent.stop="selectHighlightedOption"
          @keydown.backspace="removeLastOnEmpty"
        />
      </div>
      <ul
        v-if="isOpen && filteredOptions.length > 0"
        class="dropdown-menu show position-absolute w-100"
      >
        <li
          v-for="(option, index) in filteredOptions"
          :key="option[valueField]"
          :class="['dropdown-item', { active: highlightedIndex === index }]"
          @mousedown.prevent="selectOption(option)"
          @mouseover="highlightedIndex = index"
        >
          {{ option[displayField] }}
        </li>
      </ul>
    </div>
  </div>
</template>

<script setup>
import { computed, ref, watch } from "vue";

const props = defineProps({
  label: {
    type: [String, Boolean],
    default: false,
  },
  options: {
    type: Array,
    default: () => [],
  },
  displayField: {
    type: String,
    default: "name",
  },
  valueField: {
    type: String,
    default: "id",
  },
  placeholder: {
    type: String,
    default: "Selecione",
  },
});

// Holds only the selected values (e.g. ids); labels are resolved from options.
const selected = defineModel("modelValue", { type: Array, default: () => [] });

const searchQuery = ref("");
const isOpen = ref(false);
const highlightedIndex = ref(-1);

const selectedOptions = computed(() => selected.value
  .map((value) => props.options.find((option) => option[props.valueField] === value))
  .filter(Boolean));

const filteredOptions = computed(() => {
  const filter = searchQuery.value.trim().toLowerCase();
  return props.options.filter((option) =>
    !selected.value.includes(option[props.valueField])
    && String(option[props.displayField] ?? "").toLowerCase().includes(filter));
});

watch(filteredOptions, () => {
  highlightedIndex.value = -1;
});

const selectOption = (option) => {
  selected.value = [...selected.value, option[props.valueField]];
  searchQuery.value = "";
};

const removeOption = (option) => {
  selected.value = selected.value.filter((value) => value !== option[props.valueField]);
};

const removeLastOnEmpty = () => {
  if (!searchQuery.value && selected.value.length) {
    selected.value = selected.value.slice(0, -1);
  }
};

const navigateOptions = (direction) => {
  isOpen.value = true;
  const total = filteredOptions.value.length;
  if (!total) return;
  highlightedIndex.value = (highlightedIndex.value + direction + total) % total;
};

const selectHighlightedOption = () => {
  const option = filteredOptions.value[highlightedIndex.value];
  if (option) selectOption(option);
};

const onBlur = () => {
  isOpen.value = false;
  highlightedIndex.value = -1;
};
</script>

<style scoped>
.multi-select-wrapper {
  min-height: 38px;
  overflow-x: auto;
  padding: 0.5rem;
}

.multi-select-wrapper input {
  min-width: 6rem;
}

.multi-select-wrapper input::placeholder {
  color: #adb5bd;
}

.multi-select-wrapper input:focus {
  outline: none;
  border: none;
  box-shadow: none;
}

.dropdown-menu {
  max-height: 200px;
  overflow-y: auto;
}

.dropdown-item {
  cursor: pointer;
}

.dropdown-item.active {
  background-color: #007bff;
  color: white;
}
</style>
